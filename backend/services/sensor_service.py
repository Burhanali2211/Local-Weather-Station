from typing import Dict, List
from models.sensor_models import SensorDataResponse, SensorDataRequest

_latest_sensor_data: Dict[str, SensorDataResponse] = {
    "default": SensorDataResponse(
        device_id="default",
        indoor_temperature=25.0,
        indoor_humidity=60.0,
        pressure=1013.0,
        co2=400.0,
        pm25=8.0,
        timestamp="",
    )
}


def get_sensor_data(device_id: str = "default") -> SensorDataResponse:
    return _latest_sensor_data.get(device_id, _latest_sensor_data.get("default"))


def get_all_devices() -> Dict[str, SensorDataResponse]:
    return _latest_sensor_data


def update_sensor_data(request: SensorDataRequest) -> None:
    device_id = request.device_id or "default"
    _latest_sensor_data[device_id] = SensorDataResponse(
        device_id=device_id,
        indoor_temperature=request.indoor_temperature,
        indoor_humidity=request.indoor_humidity,
        pressure=request.pressure,
        co2=request.co2,
        pm25=request.pm25,
        timestamp=request.timestamp,
    )
