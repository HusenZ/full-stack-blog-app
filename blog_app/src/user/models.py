from sqlalchemy import Column, String, Integer
from sqlalchemy.orm import relationship
from src.utils.db import Base

class UserModel(Base):
    __tablename__ = "user_table"

    id = Column(Integer, primary_key=True)
    name = Column(String)
    username = Column(String, nullable=False, unique=True, index=True)
    hash_password = Column(String, nullable=False)
    email = Column(String, nullable=False, unique=True, index=True)

    posts = relationship(
        "PostModel",
        back_populates="author",
        cascade="all, delete-orphan"
    )
    comments = relationship("CommentModel", back_populates="user", cascade="all, delete")

    likes = relationship("LikePostModel", back_populates="user", cascade="all, delete")