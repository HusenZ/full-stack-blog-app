from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from src.posts.dtos import PaginatedPostResponseSchema, PostResponseSchema, PostSchema
from src.utils.db import get_db
from src.user.models import UserModel
from src.user.controller import get_current_user
from src.posts import controller


post_route = APIRouter(prefix="/post")

@post_route.post("/create", response_model=PostResponseSchema, status_code=status.HTTP_201_CREATED)
def create_post(body:PostSchema, db:Session=Depends(get_db), current_user:UserModel=Depends(get_current_user)):
    return controller.create_post(body, db, current_user)

@post_route.get("/get_post", response_model=PaginatedPostResponseSchema, status_code=status.HTTP_200_OK)
def get_all_post(
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=10, ge=1, le=100),
    db:Session=Depends(get_db),
    current_user:UserModel=Depends(get_current_user)
):
    return controller.get_all_posts(db, current_user, page, page_size)

@post_route.post("/{post_id}/toggle_like", status_code=status.HTTP_201_CREATED)
def like_post(post_id:int ,db:Session=Depends(get_db), current_user:UserModel=Depends(get_current_user)):
    return controller.toggle_like(post_id, db, current_user)
