import config
from models.weather_models import WeatherResponse, ForecastItem, ForecastResponse
from services.open_meteo import (
    fetch_open_meteo,
    weather_code_to_icon,
    weather_code_to_description,
)


def get_current_weather() -> WeatherResponse:
    try:
        data = fetch_open_meteo()

        current = data["current"]
        temperature = float(current["temperature_2m"])
        code = int(current.get("weathercode", 0))

        daily = data["daily"]
        temp_min = float(daily["temperature_2m_min"][0])
        temp_max = float(daily["temperature_2m_max"][0])

        return WeatherResponse(
            temperature=temperature,
            tempMin=temp_min,
            tempMax=temp_max,
            description=weather_code_to_description(code),
            icon=weather_code_to_icon(code),
            city=config.CITY_NAME,
        )
    except Exception:
        # Network down, timeout, or malformed response — return last known fallback
        return WeatherResponse(
            temperature=config.DUMMY_TEMPERATURE,
            tempMin=config.DUMMY_TEMP_MIN,
            tempMax=config.DUMMY_TEMP_MAX,
            description=config.DUMMY_DESCRIPTION,
            icon=config.DUMMY_ICON,
            city=config.CITY_NAME,
        )


def get_forecast() -> ForecastResponse:
    try:
        data = fetch_open_meteo()

        hourly = data["hourly"]
        times = hourly["time"]
        temperatures = hourly["temperature_2m"]
        codes = hourly["weathercode"]

        items = [
            ForecastItem(
                temperature=float(temperatures[i]),
                description=weather_code_to_description(int(codes[i])),
                icon=weather_code_to_icon(int(codes[i])),
                date=times[i],
            )
            for i in range(min(config.FORECAST_HOURS, len(times)))
        ]

        # Pad to FORECAST_HOURS if the API returned fewer slots than expected
        while len(items) < config.FORECAST_HOURS:
            items.append(items[-1])

        return ForecastResponse(hourly=items)

    except Exception:
        # Fallback: repeat dummy entry for all slots
        from datetime import datetime, timedelta
        now = datetime.now().replace(minute=0, second=0, microsecond=0)
        items = [
            ForecastItem(
                temperature=config.DUMMY_TEMPERATURE,
                description=config.DUMMY_DESCRIPTION,
                icon=config.DUMMY_ICON,
                date=(now + timedelta(hours=i)).isoformat(),
            )
            for i in range(config.FORECAST_HOURS)
        ]
        return ForecastResponse(hourly=items)
