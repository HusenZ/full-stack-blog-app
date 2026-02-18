from src.user.dtos import UserSchema, LoginSchema, LoginResponseSchema
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError
from src.user.models import UserModel
from src.utils.settings import settings
from fastapi import HTTPException, status, Depends
from src.utils.db import get_db
from pwdlib import PasswordHash
from datetime import datetime, timedelta
from jose import JWTError, jwt


password_hash = PasswordHash.recommended()

security = HTTPBearer(auto_error=False)

def get_password_hash(password):
    return password_hash.hash(password)

def verify_password(plain_password, hashed_password):
    return password_hash.verify(plain_password, hashed_password)

def register(body:UserSchema, db:Session):
    is_user = db.query(UserModel).filter(UserModel.username == body.username).first()
    if is_user:
        raise HTTPException(400, detail="Username already exist...")
    
    is_email = db.query(UserModel).filter(UserModel.email == body.email).first()
    if is_email:
        raise HTTPException(400, detail="email already exits")
    
    hash_password = get_password_hash(body.password)

    new_user = UserModel(
        name=body.name,
        username=body.username,
        hash_password = hash_password,
        email = body.email,
    )

    db.add(new_user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(400, detail="Username or email already exists")
    db.refresh(new_user)

    return new_user


def login_user(body:LoginSchema, db:Session):
    user = db.query(UserModel).filter(UserModel.username == body.username).first()
    if not user:
        raise HTTPException(401, detail="You Entered Wrong UserName")
    if not verify_password(body.password, user.hash_password):
        raise HTTPException(401, detail="You Entered Wrong Password")
    
    exp_time = datetime.now() + timedelta(days=settings.EXP_TIME)

    token = jwt.encode(
        {"_id": user.id, "username": user.username, "exp": exp_time.timestamp()},
        settings.SECRET_KEY,
        algorithm=settings.ALGORITHM,
    )
    response = LoginResponseSchema(username=user.username, token=token)

    return response


def get_current_user(
    credential: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db),
):
    try:  
        if not credential or credential.scheme.lower() != "bearer":
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Missing bearer token")

        token = credential.credentials
        data = jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
        user_id = data.get("_id")
        if user_id is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid token")
        
        user = db.query(UserModel).filter(UserModel.id == user_id).first()
        
        if not user:
            raise HTTPException(status_code = status.HTTP_401_UNAUTHORIZED, detail="You are unauthorized")
        
        return user
    except JWTError:
        raise HTTPException(status_code = status.HTTP_401_UNAUTHORIZED, detail="You are unauthorized")    
