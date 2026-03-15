import requests
from utils.field_util import generate_random_birthday, generate_random_password

class Customers:
    def get_all_customers(self) -> list:
        response = requests.get("https://jsonplaceholder.typicode.com/users", timeout=10)
        response.raise_for_status()
        customers = []
        for user in response.json():
            address = user['address']
            name_parts = user['name'].split()
            first_name = name_parts[0]
            last_name = name_parts[-1]

            customers.append({
                "first_name": first_name,
                "last_name": last_name,
                "email": user['email'],
                "birthday": generate_random_birthday(),
                "address": f"{address['street']} {address['suite']} {address['city']}",
                "city": address['city'],
                "state": f"{address['street'][0]}{address['suite'][0]}{address['city'][0]}",
                "zipcode": address['zipcode'],
                "password": generate_random_password(),
            })
        return customers