from uuid import uuid4

from users.models import UserCreate, UserRecord


class InMemoryUserService:
    def __init__(self) -> None:
        self._users: dict[str, UserRecord] = {}

    def create_user(self, payload: UserCreate) -> UserRecord:
        for existing in self._users.values():
            if existing.username == payload.username:
                raise ValueError(f"Username '{payload.username}' already exists")
        user_id = str(uuid4())
        record = UserRecord(
            id=user_id,
            username=payload.username,
            display_name=payload.display_name,
        )
        self._users[user_id] = record
        return record

    def get_user(self, user_id: str) -> UserRecord | None:
        return self._users.get(user_id)

    def list_users(self) -> list[UserRecord]:
        return list(self._users.values())
