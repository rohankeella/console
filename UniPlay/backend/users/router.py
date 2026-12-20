from fastapi import APIRouter, HTTPException, status

from users.models import UserCreate, UserRecord
from users.service import InMemoryUserService

router = APIRouter()
_service = InMemoryUserService()


@router.post("", response_model=UserRecord, status_code=status.HTTP_201_CREATED)
def create_user(payload: UserCreate) -> UserRecord:
    try:
        return _service.create_user(payload)
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail=str(exc)) from exc


@router.get("", response_model=list[UserRecord])
def list_users() -> list[UserRecord]:
    return _service.list_users()


@router.get("/{user_id}", response_model=UserRecord)
def get_user(user_id: str) -> UserRecord:
    user = _service.get_user(user_id)
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user
