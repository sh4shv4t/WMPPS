"""
Script to reset user passwords
"""
from app import create_app, db
from app.models.user import User

def reset_passwords():
    app = create_app()
    
    with app.app_context():
        users_passwords = {
            'admin@wmpps.org': 'Admin@123',
            'manager@wmpps.org': 'Manager@123',
            'ranger1@wmpps.org': 'Ranger@123',
            'ranger2@wmpps.org': 'Ranger@123',
            'analyst@wmpps.org': 'Analyst@123'
        }
        
        print("Resetting passwords...")
        for email, password in users_passwords.items():
            user = User.query.filter_by(email=email).first()
            if user:
                user.set_password(password)
                print(f"✓ Updated password for {email}")
            else:
                print(f"✗ User not found: {email}")
        
        db.session.commit()
        print("\n✅ All passwords updated successfully!")

if __name__ == '__main__':
    reset_passwords()

