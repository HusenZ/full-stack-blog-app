from sqlalchemy import Column, String, Integer, ForeignKey
from sqlalchemy.orm import relationship
from src.utils.db import Base

class PostModel(Base):
    __tablename__ = "post_table"

    id = Column(Integer, primary_key=True)
    title = Column(String, nullable=False)
    content = Column(String, nullable=False)

    user_id = Column(Integer, ForeignKey("user_table.id"), nullable=False)

    author = relationship("UserModel", back_populates="posts")
    likes = relationship("LikePostModel", back_populates="post", cascade="all, delete")
    comments = relationship("CommentModel", back_populates="post", cascade="all, delete")

class LikePostModel(Base):
    __tablename__ = "like_post_table"

    user_id = Column(Integer, ForeignKey("user_table.id"), nullable=False, primary_key=True)
    post_id = Column(Integer, ForeignKey("post_table.id"), nullable=False, primary_key=True)

    user = relationship("UserModel", back_populates="likes")
    post = relationship("PostModel", back_populates="likes")
