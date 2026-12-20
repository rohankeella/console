from uuid import uuid4

from profiles.models import ControllerProfile, ControllerProfileCreate


class InMemoryProfileService:
    def __init__(self) -> None:
        self._profiles: dict[str, ControllerProfile] = {}

    def create_profile(self, payload: ControllerProfileCreate) -> ControllerProfile:
        profile_id = str(uuid4())
        profile = ControllerProfile(id=profile_id, **payload.model_dump())
        self._profiles[profile_id] = profile
        return profile

    def list_by_user(self, user_id: str) -> list[ControllerProfile]:
        return [p for p in self._profiles.values() if p.user_id == user_id]

    def get_profile(self, profile_id: str) -> ControllerProfile | None:
        return self._profiles.get(profile_id)
