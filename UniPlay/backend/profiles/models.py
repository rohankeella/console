from typing import Literal

from pydantic import BaseModel, Field


class ControllerProfileCreate(BaseModel):
    user_id: str
    name: str = Field(min_length=1, max_length=64)
    deadzone: float = Field(default=0.08, ge=0.0, le=0.9)
    sensitivity: float = Field(default=1.0, ge=0.1, le=3.0)
    response_curve: Literal["linear", "exponential"] = "linear"
    haptics_enabled: bool = True


class ControllerProfile(ControllerProfileCreate):
    id: str
