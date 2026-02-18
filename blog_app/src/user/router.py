from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from src.user.dtos import UserSchema, UserResponseSchema, LoginSchema, LoginResponseSchema
from src.utils.db import get_db
from src.user import controller

user_route = APIRouter(prefix="/user")

@user_route.post("/register",response_model=UserResponseSchema, status_code = status.HTTP_201_CREATED)
def register_user(body:UserSchema, db:Session=Depends(get_db)):
    return controller.register(body, db)


@user_route.post("/login", response_model=LoginResponseSchema, status_code = status.HTTP_200_OK)
def login_user(body:LoginSchema, db:Session=Depends(get_db)):
    return controller.login_user(body, db)