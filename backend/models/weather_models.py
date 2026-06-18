from pydantic import BaseModel
from typing import List


class WeatherResponse(BaseModel):
    temperature: float
    tempMin: float
    tempMax: float
    description: str
    icon: str
    city: str


class ForecastItem(BaseModel):
    temperature: float
    description: str
    icon: str
    date: str


class ForecastResponse(BaseModel):
    hourly: List[ForecastItem]
