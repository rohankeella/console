from pydantic import BaseModel, Field


class UserCreate(BaseModel):
    username: str = Field(min_length=3, max_length=32)
    display_name: str = Field(min_length=1, max_length=64)


class UserRecord(BaseModel):
    id: str
    username: str
    display_name: str
