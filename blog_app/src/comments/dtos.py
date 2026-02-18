from pydantic import BaseModel, ConfigDict
from typing import List

class CommentSchema(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    
    id:int
    user_id:int
    post_id:int
    content:str


class PaginatedCommentResponseSchema(BaseModel):
    items: List[CommentSchema]
    total: int
    page: int
    page_size: int
    total_pages: int
