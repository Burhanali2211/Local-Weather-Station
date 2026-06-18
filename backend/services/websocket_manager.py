import json
from fastapi import WebSocket
from models.sensor_models import SensorDataResponse


class WebSocketManager:
    def __init__(self):
        self.active_connections: list[WebSocket] = []

    async def connect(self, websocket: WebSocket) -> None:
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket) -> None:
        self.active_connections.remove(websocket)

    async def broadcast_sensor_data(self, data: SensorDataResponse) -> None:
        message = json.dumps({
            "type": "sensor_update",
            "data": {
                "device_id": data.device_id,
                "indoor_temperature": data.indoor_temperature,
                "indoor_humidity": data.indoor_humidity,
                "pressure": data.pressure,
                "co2": data.co2,
                "pm25": data.pm25,
                "timestamp": data.timestamp,
            },
        })
        dead: list[WebSocket] = []
        for connection in self.active_connections:
            try:
                await connection.send_text(message)
            except Exception:
                dead.append(connection)
        for connection in dead:
            self.active_connections.remove(connection)


manager = WebSocketManager()
