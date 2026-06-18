from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from models.weather_models import WeatherResponse, ForecastResponse
from models.sensor_models import SensorDataRequest, SensorDataResponse
from services.weather_service import get_current_weather, get_forecast
from services.sensor_service import get_sensor_data, update_sensor_data
from services.websocket_manager import manager

from contextlib import asynccontextmanager
from typing import Dict
from services.mqtt_service import mqtt_service
from services.sensor_service import get_all_devices

@asynccontextmanager
async def lifespan(app: FastAPI):
    mqtt_service.connect()
    yield
    mqtt_service.disconnect()

app = FastAPI(title="Weather Backend", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def health_check():
    return {"status": "ok"}


@app.get("/weather", response_model=WeatherResponse)
def weather():
    return get_current_weather()


@app.get("/forecast", response_model=ForecastResponse)
def forecast():
    return get_forecast()


@app.get("/sensors", response_model=SensorDataResponse)
def sensors():
    return get_sensor_data()


@app.get("/devices", response_model=Dict[str, SensorDataResponse])
def devices():
    return get_all_devices()


@app.get("/devices/{device_id}", response_model=SensorDataResponse)
def device(device_id: str):
    return get_sensor_data(device_id)


@app.post("/sensor-data")
async def sensor_data(request: SensorDataRequest):
    update_sensor_data(request)
    device_id = request.device_id or "default"
    await manager.broadcast_sensor_data(get_sensor_data(device_id))
    return {"status": "ok"}


@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket)
