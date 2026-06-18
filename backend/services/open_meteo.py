import requests
import config

_BASE_URL = "https://api.open-meteo.com/v1/forecast"

# WMO weather code → OpenWeather-compatible icon code
_CODE_TO_ICON: dict[int, str] = {
    0: "01d",   # clear sky
    1: "02d",   # mainly clear
    2: "03d",   # partly cloudy
    3: "04d",   # overcast
    45: "50d",  # fog
    48: "50d",  # icy fog
    51: "09d",  # light drizzle
    53: "09d",  # moderate drizzle
    55: "09d",  # heavy drizzle
    61: "10d",  # light rain
    63: "10d",  # moderate rain
    65: "10d",  # heavy rain
    71: "13d",  # light snow
    73: "13d",  # moderate snow
    75: "13d",  # heavy snow
    77: "13d",  # snow grains
    80: "10d",  # light showers
    81: "10d",  # moderate showers
    82: "10d",  # heavy showers
    85: "13d",  # snow showers
    86: "13d",  # heavy snow showers
    95: "11d",  # thunderstorm
    96: "11d",  # thunderstorm with hail
    99: "11d",  # thunderstorm with heavy hail
}

_CODE_TO_DESCRIPTION: dict[int, str] = {
    0: "Clear Sky",
    1: "Mainly Clear",
    2: "Partly Cloudy",
    3: "Cloudy",
    45: "Foggy",
    48: "Icy Fog",
    51: "Light Drizzle",
    53: "Moderate Drizzle",
    55: "Heavy Drizzle",
    61: "Light Rain",
    63: "Moderate Rain",
    65: "Heavy Rain",
    71: "Light Snow",
    73: "Moderate Snow",
    75: "Heavy Snow",
    77: "Snow Grains",
    80: "Light Showers",
    81: "Moderate Showers",
    82: "Heavy Showers",
    85: "Snow Showers",
    86: "Heavy Snow Showers",
    95: "Thunderstorm",
    96: "Thunderstorm with Hail",
    99: "Severe Thunderstorm",
}


def weather_code_to_icon(code: int) -> str:
    return _CODE_TO_ICON.get(code, "01d")


def weather_code_to_description(code: int) -> str:
    return _CODE_TO_DESCRIPTION.get(code, "Unknown")


def fetch_open_meteo() -> dict:
    """
    Returns raw Open-Meteo JSON or raises on network/timeout failure.
    Callers are responsible for catching exceptions.
    """
    params = {
        "latitude": config.LATITUDE,
        "longitude": config.LONGITUDE,
        "current": "temperature_2m,weathercode",
        "hourly": "temperature_2m,weathercode",
        "daily": "temperature_2m_min,temperature_2m_max",
        "timezone": "auto",
        "forecast_days": 2,  # 2 days = 48 hourly slots, enough for 40 items
    }
    response = requests.get(
        _BASE_URL,
        params=params,
        timeout=config.OPEN_METEO_TIMEOUT,
    )
    response.raise_for_status()
    return response.json()
