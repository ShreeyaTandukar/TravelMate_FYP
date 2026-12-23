
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
from datetime import datetime, timedelta, timezone

from ..models.user import User
from ..models.role import Role
from ..models.accommodation import Accommodation
from ..schemas.schema import (
    Register,
    Login,
    HotelAdminRegisterRequest,
    ReceptionistRegisterRequest
)
from ..models.hotel_staff import HotelStaff

from ..security import (
    hash_password,
    verifypassword,
    create_token,
    create_refresh_token,
    create_pending_token
)


# HELPER: Find a role using its name
def get_role_by_name(role_name: str, db: Session):

    role = db.query(Role).filter(
        Role.role_name == role_name
    ).first()

    if not role:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Role '{role_name}' is not configured."
        )

    return role


# CUSTOMER REGISTRATION
def register(data: Register, db: Session):

    existing_user = db.query(User).filter(
        User.email == data.email
    ).first()

    if existing_user:
        return None

    customer_role = get_role_by_name("customer", db)

    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hash_password(data.password),
        role="customer",
        role_id=customer_role.role_id,
        account_status="active"
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user


# SHARED HELPER: Create a pending hotel staff registration
def create_hotel_staff_request(
    data,
    requested_role: str,
    db: Session,
    verification_details: str | None = None
):

    # Check whether email already exists
    existing_user = db.query(User).filter(
        User.email == data.email
    ).first()

    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email is already registered."
        )

    # Check whether selected hotel exists
    accommodation = db.query(Accommodation).filter(
        Accommodation.id == data.accommodation_id
    ).first()

    if not accommodation:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Selected hotel does not exist."
        )

    # Assign the customer role until approval
    customer_role = get_role_by_name("customer", db)

    # Create pending application
    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hash_password(data.password),

        # Actual role remains customer until approval
        role="customer",
        role_id=customer_role.role_id,

        account_status="pending",

        # Store the requested role separately
        requested_role=requested_role,

        # Store selected hotel and contact information
        requested_accommodation_id=data.accommodation_id,
        contact_number=data.contact_number,
        verification_details=verification_details
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user


# HOTEL ADMIN REGISTRATION
def register_hotel_admin(
    data: HotelAdminRegisterRequest,
    db: Session
):

    return create_hotel_staff_request(
        data=data,
        requested_role="hotel_admin",
        db=db,
        verification_details=data.verification_details
    )


# HOTEL RECEPTIONIST REGISTRATION
def register_receptionist(
    data: ReceptionistRegisterRequest,
    db: Session
):

    return create_hotel_staff_request(
        data=data,
        requested_role="hotel_receptionist",
        db=db
    )


# USER LOGIN
def login_user(data: Login, db: Session):

    user = db.query(User).filter(
        User.email == data.email
    ).first()

    if not user:
        return None

    current_time = datetime.now(
        timezone.utc
    ).replace(tzinfo=None)

    # Check account lock
    if user.locked_until:

        if user.locked_until > current_time:
            return {
                "error": "account_locked",
                "locked_until": user.locked_until.isoformat()
            }

        user.failed_login_attempts = 0
        user.locked_until = None
        db.commit()

    # Check password
    if not verifypassword(
        data.password,
        user.password_hash
    ):

        user.failed_login_attempts += 1

        # Lock account after 5 incorrect attempts
        if user.failed_login_attempts >= 5:

            user.locked_until = (
                current_time + timedelta(minutes=15)
            )

            db.commit()

            return {
                "error": "account_locked",
                "locked_until": user.locked_until.isoformat()
            }

        db.commit()
        return None
    # reject registration that were not approved
    if user.account_status == "rejected":
        return {"error": "registration_rejected"}
    #reset login attempts after successful password verification
    user.failed_login_attempts = 0
    user.locked_until = None
    db.commit()
    #pending applicatants recieve a restricted token
    if user.account_status == "pending":
        if user.requested_role not in [
            "hotel_admin",
            "hotel_receptionist"
        ]:
            return {"error":"pending_approval"}
        pending_token = create_pending_token(user.id)
        return{
            "access_token": pending_token,
            "token_type":"pending",
            "user": {
                "id": user.id,
                "full_name": user.full_name,
                "email": user.email,
                "role": user.role,
                "requested_role": user.requested_role,
                "account_status": user.account_status
            }
        }
    #Normal successful login
    access_token = create_token(user.id)
    refresh_token = create_refresh_token(user.id)
    return{
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer",
        "user":{
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "role": user.role,
            "role_id": user.role_id
        }
    }
def review_staff_application(
        application_id:int,
        decision: str,
        reviewer: User,
        db: Session
):
    #find the pending applicant
    applicant = db.query(User).filter(
        User.id == application_id
    ).first()
    if applicant is None:
        raise HTTPException(
            status_code=404,
            detail="Application not found"
        )
    if applicant.account_status !="pending":
        raise HTTPException(
            status_code=400,
            detail= "This application has already been reviewed"
        )
    #determin which application the reviewer can handle
    if reviewer.role == "overall_admin":
        if applicant.requested_role != "hotel_admin":
            raise HTTPException(
                status_code=403,
                detail="Overall admin can only review hotel admin applicants."
            )
    elif reviewer.role == "hotel_admin":
        if applicant.requested_role !="hotel_receptionist":
            raise HTTPException(
                status_code=403,
                detail="Hotel Admin only review Receptionist applications."
            )
        #find the reviwer's assigned accommodation
        reviewer_assignment = db.query(HotelStaff).filter(
            HotelStaff.user_id == reviewer.id,
            HotelStaff.is_active == True
        ).first()
        if reviewer_assignment is None:
            raise HTTPException(
                status_code=403,
                detail="You are not assigned to an active accommodation."
             )
        #ensure the receptionist applied to this same accommodation
        if applicant.requested_accommodation_id != reviewer_assignment.accommodation_id:
            raise HTTPException(
                status_code=403,
                detail="You cannot review applications for another accommodation."
            )
    else:
        raise HTTPException(
            status_code=403,
            detail="you are not allowed to review applications."
         )
    #validate the decision
    if decision not in ["approve","reject"]:
        raise HTTPException(
            status_code=400,
            detail="decision must be approved or reject"
        )
    #reject application
    if decision == "reject":
        applicant.account_status = "rejected"
        db.commit()
        db.refresh(applicant)
        return applicant
    #approve applicantion
    requested_role = applicant.requested_role
    role = get_role_by_name(requested_role,db)
    if applicant.requested_accommodation_id is None:
        raise HTTPException(
            status_code=400,
            detail="Applicant has no accommodation assigned"
        )
    applicant.role = requested_role
    applicant.role_id = role.role_id
    applicant.account_status = "active"
    #create hotel staff assignment
    staff_assignment = HotelStaff(
        user_id=applicant.id,
        accommodation_id = applicant.requested_accommodation_id,
        is_active = True
    )
    db.add(staff_assignment)
    db.commit()
    db.refresh(applicant)
    return applicant
