from sqlalchemy.orm import Session
from src.user.models import UserModel
from src.comments.models import CommentModel
from src.comments.dtos import CommentSchema
from src.utils.pagination import pagination_meta

def get_post_comments(post_id:int, db:Session, page: int, page_size: int):
    comments_query = db.query(CommentModel).filter(CommentModel.post_id == post_id).order_by(CommentModel.id.desc())
    total = comments_query.count()
    offset = (page - 1) * page_size
    comments = comments_query.offset(offset).limit(page_size).all()
    return {
        "items": comments,
        **pagination_meta(total=total, page=page, page_size=page_size),
    }

def post_comment(body:CommentSchema, db:Session, current_user:UserModel):
    data = body.model_dump()
    new_comment=CommentModel(content=data["content"], user_id=data["user_id"], post_id=data["post_id"])
    db.add(new_comment)
    db.commit()
    db.refresh(new_comment)

    return new_comment
