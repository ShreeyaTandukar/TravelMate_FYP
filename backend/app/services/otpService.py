import os
import hashlib
import hmac
import secrets


def generateOPT():
    #Generation of secure xis-digit otp
    return f"{secrets.randbelow(900000) + 100000}"
def hashedOPT(opt: str):
    #hashed OPT 
    secret =os.getenv("PASSWORD_RESET_SECRET")
    if not secret:
        raise RuntimeError("PASSWORD_RESET_SECRET is not configured")
    return hmac.new(
        secret.encode(),
        opt.encode(),
        hashlib.sha256
    ).hexdigest()
def verifyOPT(opt: str, stored_hash: str):
    #compare submitted OTP with stored hash
    return hmac.compare_digest(
        hashedOPT(opt),
        stored_hash
    )