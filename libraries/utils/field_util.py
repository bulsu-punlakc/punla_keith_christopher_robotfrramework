import random
import string
import calendar
from datetime import date, timedelta

def generate_random_birthday(starting_year:int = 1999, end_year:int = 2006) -> str:
    year = random.randint(starting_year, end_year)
    month = random.randint(1, 12)
    max_day = calendar.monthrange(year, month)[1]
    day = random.randint(1, max_day)

    return f"{str(day).zfill(2)}/{str(month).zfill(2)}/{year}"

def generate_random_password(length:int = 8) -> str:
    characters = string.ascii_letters + string.digits + "!@#$%"
    return ''.join(random.choice(characters) for _ in range(length))