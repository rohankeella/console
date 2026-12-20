from fastapi import APIRouter, HTTPException, Query, status

from profiles.models import ControllerProfile, ControllerProfileCreate
from profiles.service import InMemoryProfileService

router = APIRouter()
_service = InMemoryProfileService()


@router.post("", response_model=ControllerProfile, status_code=status.HTTP_201_CREATED)
def create_profile(payload: ControllerProfileCreate) -> ControllerProfile:
    return _service.create_profile(payload)


@router.get("", response_model=list[ControllerProfile])
def list_profiles(user_id: str = Query(...)) -> list[ControllerProfile]:
    return _service.list_by_user(user_id)


@router.get("/{profile_id}", response_model=ControllerProfile)
def get_profile(profile_id: str) -> ControllerProfile:
    profile = _service.get_profile(profile_id)
    if profile is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Profile not found")
    return profile
