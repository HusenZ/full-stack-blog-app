from pydantic import BaseModel, ConfigDict
from typing import List

class PostSchema(BaseModel):
    title:str
    content:str

class PostResponseSchema(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id:int
    title:str
    content:str
    user_id:int
    total_likes:int
    is_liked:bool


class PaginatedPostResponseSchema(BaseModel):
    items: List[PostResponseSchema]
    total: int
    page: int
    page_size: int
    total_pages: int

class LikePostReponseSchema(BaseModel):
    model_config=ConfigDict(from_attributes=True)

    post_id:int
    user_id:int
