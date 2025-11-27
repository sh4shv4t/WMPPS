import unittest
from app import create_app
from app.models import db

class TestAuthIntegration(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.app = create_app('testing')
        cls.client = cls.app.test_client()
        with cls.app.app_context():
            db.create_all()

    @classmethod
    def tearDownClass(cls):
        with cls.app.app_context():
            db.drop_all()

    def test_login_endpoint_success(self):
        self.client.post('/auth/register', json={
            'username': 'test_user',
            'password': 'correct_password'
        })
        response = self.client.post('/auth/login', json={
            'username': 'test_user',
            'password': 'correct_password'
        })
        self.assertEqual(response.status_code, 200)
        self.assertIn('token', response.get_json())

    def test_login_endpoint_failure(self):
        response = self.client.post('/auth/login', json={
            'username': 'test_user',
            'password': 'wrong_password'
        })
        self.assertEqual(response.status_code, 401)
        self.assertIn('error', response.get_json())

    def test_register_endpoint(self):
        response = self.client.post('/auth/register', json={
            'username': 'new_user',
            'password': 'new_password'
        })
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.get_json()['message'], 'User registered successfully')

    def test_register_existing_user(self):
        self.client.post('/auth/register', json={
            'username': 'existing_user',
            'password': 'password'
        })
        response = self.client.post('/auth/register', json={
            'username': 'existing_user',
            'password': 'password'
        })
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()['message'], 'User already exists')

if __name__ == '__main__':
    unittest.main()