from typing import Optional
from pydantic import BaseModel


class SensorDataRequest(BaseModel):
    device_id: Optional[str] = "default"
    indoor_temperature: float
    indoor_humidity: float
    pressure: float
    co2: float
    pm25: float
    timestamp: str


class SensorDataResponse(BaseModel):
    device_id: Optional[str] = "default"
    indoor_temperature: float
    indoor_humidity: float
    pressure: float
    co2: float
    pm25: float
    timestamp: str

class DeviceRegistrationRequest(BaseModel):
    device_id: str
    name: str
    type: str

class DeviceInfo(BaseModel):
    device_id: str
    name: str
    type: str
    registered_at: str
