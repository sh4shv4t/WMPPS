# Test Plan
## Wildlife Monitoring and Poaching Prevention System (WMPPS)

**Version**: 1.0  
**Date**: October 7, 2025

---

## 1. Test Strategy

### 1.1 Testing Levels

1. **Unit Testing**: Individual functions and methods
2. **Integration Testing**: API endpoints and database operations
3. **System Testing**: Complete workflows end-to-end
4. **Performance Testing**: Load and stress testing
5. **Security Testing**: Penetration testing and vulnerability assessment

### 1.2 Test Coverage Goals

- Critical paths: 100%
- Business logic: > 90%
- Overall code coverage: > 80%

---

## 2. Unit Testing

### 2.1 Backend Unit Tests (Python/pytest)

**Test File Structure**:
```
tests/
├── test_models.py
├── test_controllers.py
├── test_services.py
└── test_utils.py
```

**Example Test Cases**:

```python
# tests/test_models.py
import pytest
from app.models.user import User

def test_user_password_hashing():
    """Test password hashing and verification"""
    user = User(email="test@example.com")
    user.set_password("testpassword")
    
    assert user.check_password("testpassword")
    assert not user.check_password("wrongpassword")

def test_user_to_dict():
    """Test user serialization"""
    user = User(
        email="test@example.com",
        full_name="Test User",
        role_id=1
    )
    data = user.to_dict()
    
    assert data['email'] == "test@example.com"
    assert data['full_name'] == "Test User"
    assert 'password_hash' not in data
```

**Running Tests**:
```bash
cd src/backend
pytest tests/ -v --cov=app --cov-report=html
```

### 2.2 Frontend Unit Tests (Jest/React Testing Library)

**Example Test Cases**:

```javascript
// src/components/__tests__/AlertCard.test.js
import { render, screen } from '@testing-library/react';
import AlertCard from '../AlertCard';

test('renders alert with correct priority', () => {
  const alert = {
    alert_id: '123',
    alert_type: 'human_detection',
    priority: 'high',
    description: 'Test alert'
  };
  
  render(<AlertCard alert={alert} />);
  expect(screen.getByText(/Test alert/i)).toBeInTheDocument();
  expect(screen.getByText(/high/i)).toBeInTheDocument();
});
```

---

## 3. Integration Testing

### 3.1 API Endpoint Tests

**Test Categories**:
1. Authentication endpoints
2. CRUD operations
3. Complex queries
4. Error handling

**Example Test**:

```python
# tests/test_api_alerts.py
def test_create_alert(client, auth_headers):
    """Test creating a new alert"""
    data = {
        'alert_type': 'human_detection',
        'priority': 'high',
        'latitude': -1.2345,
        'longitude': 36.7890,
        'description': 'Test alert'
    }
    
    response = client.post('/api/v1/alerts', 
                          json=data, 
                          headers=auth_headers)
    
    assert response.status_code == 201
    assert 'alert_id' in response.json
```

---

## 4. System Testing

### 4.1 Test Scenarios

| Scenario ID | Scenario Name | Steps | Expected Result |
|-------------|---------------|-------|-----------------|
| ST-001 | User Login | 1. Navigate to login<br>2. Enter credentials<br>3. Submit | Dashboard displayed, token stored |
| ST-002 | Create Alert | 1. Login as admin<br>2. Navigate to alerts<br>3. Fill form<br>4. Submit | Alert created, notifications sent |
| ST-003 | Track Animal | 1. Login as ranger<br>2. View map<br>3. Select animal | Animal location and history displayed |
| ST-004 | Assign Alert | 1. Login as dispatcher<br>2. View alerts<br>3. Assign to ranger | Ranger receives notification |

### 4.2 End-to-End Tests (Selenium)

```python
from selenium import webdriver
from selenium.webdriver.common.by import By

def test_login_flow():
    driver = webdriver.Chrome()
    driver.get('http://localhost:3000')
    
    # Find and fill login form
    email_input = driver.find_element(By.NAME, 'email')
    password_input = driver.find_element(By.NAME, 'password')
    
    email_input.send_keys('ranger1@wmpps.org')
    password_input.send_keys('password123')
    
    # Submit form
    submit_button = driver.find_element(By.CSS_SELECTOR, 'button[type="submit"]')
    submit_button.click()
    
    # Verify redirect to dashboard
    assert 'dashboard' in driver.current_url
    
    driver.quit()
```

---

## 5. Performance Testing

### 5.1 Load Testing (Locust)

**Test Configuration**:
```python
from locust import HttpUser, task, between

class WMPPSUser(HttpUser):
    wait_time = between(1, 3)
    
    def on_start(self):
        # Login
        response = self.client.post('/api/v1/auth/login', json={
            'email': 'test@wmpps.org',
            'password': 'password123'
        })
        self.token = response.json()['token']
    
    @task(3)
    def get_alerts(self):
        self.client.get('/api/v1/alerts',
                       headers={'Authorization': f'Bearer {self.token}'})
    
    @task(2)
    def get_animals(self):
        self.client.get('/api/v1/animals',
                       headers={'Authorization': f'Bearer {self.token}'})
    
    @task(1)
    def get_dashboard(self):
        self.client.get('/api/v1/analytics/dashboard',
                       headers={'Authorization': f'Bearer {self.token}'})
```

**Performance Targets**:
- API Response Time: < 500ms (95th percentile)
- Concurrent Users: 100
- Requests/second: 1000
- Error Rate: < 1%

---

## 6. Security Testing

### 6.1 Security Test Cases

| Test ID | Test Case | Method |
|---------|-----------|--------|
| SEC-001 | SQL Injection | Try malicious SQL in input fields |
| SEC-002 | XSS Attack | Inject JavaScript in text fields |
| SEC-003 | CSRF Protection | Attempt state-changing operations without token |
| SEC-004 | Authentication Bypass | Access protected routes without token |
| SEC-005 | Authorization Check | Access resources as unauthorized user |
| SEC-006 | Password Strength | Test weak passwords |
| SEC-007 | Session Management | Test token expiration |

### 6.2 Penetration Testing Tools

- **OWASP ZAP**: Automated vulnerability scanner
- **Burp Suite**: Manual penetration testing
- **SQLMap**: SQL injection testing
- **Nmap**: Network scanning

---

## 7. Test Execution Schedule

| Phase | Duration | Activities |
|-------|----------|------------|
| Unit Testing | Continuous | Run on every commit |
| Integration Testing | Daily | Automated nightly builds |
| System Testing | Weekly | Sprint testing |
| Performance Testing | Monthly | Load and stress tests |
| Security Testing | Quarterly | Penetration testing |

---

## 8. Bug Tracking

### 8.1 Bug Severity Levels

- **Critical**: System crash, data loss
- **High**: Major feature broken
- **Medium**: Minor feature issue
- **Low**: Cosmetic issue

### 8.2 Bug Report Template

```markdown
**Bug ID**: BUG-001
**Title**: Unable to create alert
**Severity**: High
**Steps to Reproduce**:
1. Login as admin
2. Navigate to alerts
3. Click "Create Alert"
4. Fill form and submit

**Expected**: Alert created successfully
**Actual**: 500 error returned
**Environment**: Production
**Screenshots**: [attached]
```

---

## 9. Test Metrics

### 9.1 Key Metrics

- **Test Coverage**: Percentage of code covered by tests
- **Pass Rate**: Percentage of tests passing
- **Defect Density**: Bugs per 1000 lines of code
- **Mean Time to Detect (MTTD)**: Average time to find bugs
- **Mean Time to Resolve (MTTR)**: Average time to fix bugs

### 9.2 Acceptance Criteria

- Unit test coverage > 80%
- Integration test pass rate > 95%
- No critical bugs in production
- Performance targets met
- Security vulnerabilities addressed

---

**End of Test Plan**

