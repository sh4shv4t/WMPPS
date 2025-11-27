import unittest
import requests

BASE_URL = 'http://localhost:5001'

class TestAuthEndToEnd(unittest.TestCase):

    def test_login(self):
        response = requests.post(f'{BASE_URL}/auth/login', json={
            'username': 'test_user',
            'password': 'correct_password'
        })
        self.assertEqual(response.status_code, 200)
        self.assertIn('token', response.json())

    def test_register_and_login(self):
        # Register a new user
        register_response = requests.post(f'{BASE_URL}/auth/register', json={
            'username': 'end2end_user',
            'password': 'end2end_password'
        })
        self.assertEqual(register_response.status_code, 201)
        self.assertEqual(register_response.json()['message'], 'User registered successfully')

        # Login with the new user
        login_response = requests.post(f'{BASE_URL}/auth/login', json={
            'username': 'end2end_user',
            'password': 'end2end_password'
        })
        self.assertEqual(login_response.status_code, 200)
        self.assertIn('token', login_response.json())

    def test_login_failure(self):
        response = requests.post(f'{BASE_URL}/auth/login', json={
            'username': 'nonexistent_user',
            'password': 'wrong_password'
        })
        self.assertEqual(response.status_code, 401)
        self.assertIn('error', response.json())

    def test_register_existing_user(self):
        # Register a user
        requests.post(f'{BASE_URL}/auth/register', json={
            'username': 'duplicate_user',
            'password': 'password'
        })

        # Try registering the same user again
        response = requests.post(f'{BASE_URL}/auth/register', json={
            'username': 'duplicate_user',
            'password': 'password'
        })
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json()['message'], 'User already exists')

if __name__ == '__main__':
    unittest.main()