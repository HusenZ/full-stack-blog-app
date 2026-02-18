from sqlalchemy.orm import Session
from src.posts.dtos import PostResponseSchema, PostSchema
from src.user.models import UserModel
from src.posts.models import PostModel, LikePostModel
from fastapi import HTTPException
from sqlalchemy import func
from src.utils.pagination import pagination_meta

def create_post(body:PostSchema, db:Session, current_user:UserModel):
    data=body.model_dump()
    new_post = PostModel(title=data["title"], content=data["content"], user_id=current_user.id)
    db.add(new_post)
    db.commit()
    db.refresh(new_post)

    return new_post

def get_all_posts(db: Session, current_user: UserModel, page: int, page_size: int):
    posts_query = db.query(PostModel).order_by(PostModel.id.desc())
    total = posts_query.count()
    offset = (page - 1) * page_size
    posts = posts_query.offset(offset).limit(page_size).all()

    response = []

    for post in posts:

        # total likes count
        total_likes = db.query(func.count(LikePostModel.post_id))\
            .filter(LikePostModel.post_id == post.id)\
            .scalar()

        # check if current user liked
        liked = db.query(LikePostModel)\
            .filter(
                LikePostModel.post_id == post.id,
                LikePostModel.user_id == current_user.id
            )\
            .first()

        response.append(
            PostResponseSchema(
                id=post.id,
                title=post.title,
                user_id=post.user_id,
                content=post.content,
                total_likes=total_likes,
                is_liked=liked is not None
            )
        )

    return {
        "items": response,
        **pagination_meta(total=total, page=page, page_size=page_size),
    }


def toggle_like(post_id: int, db: Session, current_user: UserModel):

    post = db.get(PostModel, post_id)
    if not post:
        raise HTTPException(status_code=404, detail="Post not found")

    like = db.query(LikePostModel).filter(
        LikePostModel.post_id == post_id,
        LikePostModel.user_id == current_user.id
    ).first()

    # If already liked → UNLIKE
    if like:
        db.delete(like)
        db.commit()
        return {"liked": False}

    # If not liked → LIKE
    new_like = LikePostModel(
        user_id=current_user.id,
        post_id=post_id
    )
    db.add(new_like)
    db.commit()

    return {"liked": True}
