
from sqlalchemy import Column, Integer, String, Boolean, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class PackingItem(Base):
    __tablename__ = "packing_items"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key
    packing_list_id = Column(
        Integer,
        ForeignKey("packing_lists.id"),
        nullable=False,
        index=True
    )

    # Packing item information
    item_name = Column(String(150), nullable=False)
    quantity = Column(Integer, nullable=False, default=1)
    is_packed = Column(Boolean, nullable=False, default=False)

    # Relationship
    packing_list = relationship("PackingList")
