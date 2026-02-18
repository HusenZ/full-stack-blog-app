from fastapi import FastAPI
from src.utils.db import Base, engine
from src.user.router import user_route
from src.posts.router import post_route
from src.comments.router import comment_route

Base.metadata.create_all(engine)

app = FastAPI(title="Blogs app")

app.include_router(post_route)
app.include_router(user_route)
app.include_router(comment_route)