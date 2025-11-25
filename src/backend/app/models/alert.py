"""
Alert and Incident Models
"""
from app import db
from datetime import datetime
import uuid
from geoalchemy2 import Geometry


class Alert(db.Model):
    __tablename__ = 'alerts'
    
    alert_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    alert_type = db.Column(db.String(50), nullable=False)
    priority = db.Column(db.String(20), nullable=False)
    status = db.Column(db.String(30), default='new')
    location = db.Column(Geometry('POINT', srid=4326), nullable=False)
    location_description = db.Column(db.String(200))
    description = db.Column(db.Text)
    source_type = db.Column(db.String(50))
    source_id = db.Column(db.String(36))
    alert_metadata = db.Column('metadata', db.JSON, default={})
    created_at = db.Column(db.DateTime, default=datetime.utcnow, index=True)
    acknowledged_at = db.Column(db.DateTime)
    resolved_at = db.Column(db.DateTime)
    resolution_notes = db.Column(db.Text)
    
    # Relationships
    assignments = db.relationship('AlertAssignment', back_populates='alert', lazy='dynamic')
    
    def to_dict(self):
        return {
            'alert_id': self.alert_id,
            'alert_type': self.alert_type,
            'priority': self.priority,
            'status': self.status,
            'location_description': self.location_description,
            'description': self.description,
            'source_type': self.source_type,
            'metadata': self.alert_metadata,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'resolved_at': self.resolved_at.isoformat() if self.resolved_at else None
        }


class AlertAssignment(db.Model):
    __tablename__ = 'alert_assignments'
    
    assignment_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    alert_id = db.Column(db.String(36), db.ForeignKey('alerts.alert_id'), nullable=False)
    ranger_id = db.Column(db.String(36), db.ForeignKey('users.user_id'), nullable=False)
    assigned_by = db.Column(db.String(36), db.ForeignKey('users.user_id'), nullable=False)
    assigned_at = db.Column(db.DateTime, default=datetime.utcnow)
    accepted_at = db.Column(db.DateTime)
    declined_at = db.Column(db.DateTime)
    status = db.Column(db.String(20), default='pending')
    decline_reason = db.Column(db.Text)
    
    # Relationships
    alert = db.relationship('Alert', back_populates='assignments')
    
    def to_dict(self):
        return {
            'assignment_id': self.assignment_id,
            'alert_id': self.alert_id,
            'ranger_id': self.ranger_id,
            'status': self.status,
            'assigned_at': self.assigned_at.isoformat() if self.assigned_at else None,
            'accepted_at': self.accepted_at.isoformat() if self.accepted_at else None
        }


class Incident(db.Model):
    __tablename__ = 'incidents'
    
    incident_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    incident_type = db.Column(db.String(50), nullable=False)
    location = db.Column(Geometry('POINT', srid=4326), nullable=False)
    location_description = db.Column(db.String(200))
    reported_by = db.Column(db.String(36), db.ForeignKey('users.user_id'), nullable=False)
    reported_at = db.Column(db.DateTime, default=datetime.utcnow)
    occurred_at = db.Column(db.DateTime)
    severity = db.Column(db.String(20))
    status = db.Column(db.String(30), default='reported')
    title = db.Column(db.String(200))
    description = db.Column(db.Text)
    related_alert_id = db.Column(db.String(36), db.ForeignKey('alerts.alert_id'))
    suspects_count = db.Column(db.Integer, default=0)
    weapons_found = db.Column(db.Boolean, default=False)
    arrests_made = db.Column(db.Integer, default=0)
    resolution_summary = db.Column(db.Text)
    closed_at = db.Column(db.DateTime)
    
    def to_dict(self):
        return {
            'incident_id': self.incident_id,
            'incident_type': self.incident_type,
            'title': self.title,
            'description': self.description,
            'severity': self.severity,
            'status': self.status,
            'suspects_count': self.suspects_count,
            'weapons_found': self.weapons_found,
            'arrests_made': self.arrests_made,
            'reported_at': self.reported_at.isoformat() if self.reported_at else None,
            'occurred_at': self.occurred_at.isoformat() if self.occurred_at else None
        }

