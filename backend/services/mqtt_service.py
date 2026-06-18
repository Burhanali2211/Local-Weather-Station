import json
import asyncio
from datetime import datetime
import paho.mqtt.client as mqtt
from models.sensor_models import SensorDataRequest
from services.sensor_service import update_sensor_data, get_sensor_data
from services.websocket_manager import manager

MQTT_BROKER = "test.mosquitto.org"
MQTT_PORT = 1883
MQTT_TOPIC = "weather/sensors/+"

class MQTTService:
    def __init__(self):
        self.client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
        self.client.on_connect = self.on_connect
        self.client.on_message = self.on_message
        self.loop = None

    def connect(self):
        self.loop = asyncio.get_running_loop()
        try:
            self.client.connect(MQTT_BROKER, MQTT_PORT, 60)
            self.client.loop_start()
            print(f"Connected to MQTT Broker: {MQTT_BROKER}")
        except Exception as e:
            print(f"Failed to connect to MQTT: {e}")

    def disconnect(self):
        self.client.loop_stop()
        self.client.disconnect()

    def on_connect(self, client, userdata, flags, reason_code, properties):
        print(f"MQTT connected with result code {reason_code}")
        client.subscribe(MQTT_TOPIC)

    def on_message(self, client, userdata, msg):
        try:
            payload = json.loads(msg.payload.decode())
            device_id = payload.get("device_id", "default")
            
            request = SensorDataRequest(
                device_id=device_id,
                indoor_temperature=payload.get("temperature", 0.0),
                indoor_humidity=payload.get("humidity", 0.0),
                pressure=payload.get("pressure", 0.0),
                co2=payload.get("co2", 0.0),
                pm25=payload.get("pm25", 0.0),
                timestamp=datetime.now().isoformat()
            )
            
            update_sensor_data(request)
            
            # Broadcast the specific device update via WebSocket
            if self.loop and self.loop.is_running():
                updated_data = get_sensor_data(device_id)
                asyncio.run_coroutine_threadsafe(
                    manager.broadcast_sensor_data(updated_data),
                    self.loop
                )
                
        except Exception as e:
            print(f"Error processing MQTT message: {e}")

mqtt_service = MQTTService()
