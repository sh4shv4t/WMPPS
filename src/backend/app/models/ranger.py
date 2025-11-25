"""
Ranger Management Models
"""
from app import db
from datetime import datetime
import uuid
from geoalchemy2 import Geometry


class Ranger(db.Model):
    __tablename__ = 'rangers'
    
    ranger_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = db.Column(db.String(36), db.ForeignKey('users.user_id'), unique=True, nullable=False)
    badge_number = db.Column(db.String(50), unique=True)
    assigned_area = db.Column(Geometry('POLYGON', srid=4326))
    current_location = db.Column(Geometry('POINT', srid=4326))
    availability_status = db.Column(db.String(20), default='off_duty')
    on_duty = db.Column(db.Boolean, default=False)
    last_location_update = db.Column(db.DateTime)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    
    # Relationships
    user = db.relationship('User', back_populates='ranger')
    patrol_logs = db.relationship('PatrolLog', back_populates='ranger', lazy='dynamic')
    
    def to_dict(self):
        return {
            'ranger_id': self.ranger_id,
            'user_id': self.user_id,
            'badge_number': self.badge_number,
            'availability_status': self.availability_status,
            'on_duty': self.on_duty,
            'last_location_update': self.last_location_update.isoformat() if self.last_location_update else None,
            'user': self.user.to_dict() if self.user else None
        }


class PatrolLog(db.Model):
    __tablename__ = 'patrol_logs'
    
    log_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    ranger_id = db.Column(db.String(36), db.ForeignKey('rangers.ranger_id'), nullable=False)
    start_time = db.Column(db.DateTime, nullable=False)
    end_time = db.Column(db.DateTime)
    observations = db.Column(db.Text)
    notes = db.Column(db.Text)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    
    # Relationships
    ranger = db.relationship('Ranger', back_populates='patrol_logs')
    
    def to_dict(self):
        return {
            'log_id': self.log_id,
            'ranger_id': self.ranger_id,
            'start_time': self.start_time.isoformat() if self.start_time else None,
            'end_time': self.end_time.isoformat() if self.end_time else None,
            'observations': self.observations,
            'notes': self.notes
        }


class Task(db.Model):
    __tablename__ = 'tasks'
    
    task_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    assigned_to = db.Column(db.String(36), db.ForeignKey('users.user_id'))
    assigned_by = db.Column(db.String(36), db.ForeignKey('users.user_id'))
    priority = db.Column(db.String(20))
    status = db.Column(db.String(20), default='pending')
    due_date = db.Column(db.DateTime)
    location = db.Column(Geometry('POINT', srid=4326))
    completed_at = db.Column(db.DateTime)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    
    def to_dict(self):
        return {
            'task_id': self.task_id,
            'title': self.title,
            'description': self.description,
            'priority': self.priority,
            'status': self.status,
            'due_date': self.due_date.isoformat() if self.due_date else None,
            'created_at': self.created_at.isoformat() if self.created_at else None
        }

