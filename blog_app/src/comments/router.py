from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from src.utils.db import get_db
from src.user.controller import get_current_user
from src.comments.dtos import CommentSchema, PaginatedCommentResponseSchema
from src.user.models import UserModel
from src.comments import controller

comment_route=APIRouter(prefix="/comment")

@comment_route.get("/{post_id}", response_model=PaginatedCommentResponseSchema, status_code=status.HTTP_200_OK)
def get_post_comments(
    post_id:int,
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=10, ge=1, le=100),
    db:Session=Depends(get_db)
):
    return controller.get_post_comments(post_id, db, page, page_size)

@comment_route.post("/add", response_model=CommentSchema, status_code=status.HTTP_201_CREATED)
def post_comment(body:CommentSchema, db:Session=Depends(get_db), current_user:UserModel=Depends(get_current_user)):
    return controller.post_comment(body, db, current_user)
