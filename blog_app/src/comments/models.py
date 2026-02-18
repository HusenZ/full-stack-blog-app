from sqlalchemy import Column, String, Integer, ForeignKey
from sqlalchemy.orm import relationship
from src.utils.db import Base


class CommentModel(Base):
    __tablename__="comments_table"
    id=Column(Integer, primary_key=True)
    content=Column(String, nullable=False)
    user_id=Column(Integer, ForeignKey("user_table.id"), nullable=False)
    post_id=Column(Integer, ForeignKey("post_table.id"), nullable=False)

    user=relationship("UserModel", back_populates="comments")
    post= relationship("PostModel", back_populates="comments")

