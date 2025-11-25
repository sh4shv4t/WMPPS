"""
Animal and Wildlife Tracking Models
"""
from app import db
from datetime import datetime
import uuid
from geoalchemy2 import Geometry
from sqlalchemy.dialects.postgresql import UUID


class Species(db.Model):
    __tablename__ = 'species'
    
    species_id = db.Column(db.Integer, primary_key=True)
    common_name = db.Column(db.String(100), nullable=False)
    scientific_name = db.Column(db.String(200), unique=True, nullable=False)
    conservation_status = db.Column(db.String(10))
    description = db.Column(db.Text)
    photo = db.Column(db.String(500))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    
    # Relationships
    animals = db.relationship('Animal', back_populates='species')
    
    def to_dict(self):
        return {
            'species_id': self.species_id,
            'common_name': self.common_name,
            'scientific_name': self.scientific_name,
            'conservation_status': self.conservation_status,
            'description': self.description
        }


class Animal(db.Model):
    __tablename__ = 'animals'
    
    animal_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    species_id = db.Column(db.Integer, db.ForeignKey('species.species_id'), nullable=False)
    name = db.Column(db.String(100))
    tag_number = db.Column(db.String(50), unique=True)
    age = db.Column(db.Integer)
    sex = db.Column(db.String(10))
    collar_id = db.Column(db.String(50), unique=True)
    weight = db.Column(db.Numeric(10, 2))
    health_status = db.Column(db.Text)
    status = db.Column(db.String(20), default='active')
    notes = db.Column(db.Text)
    photo = db.Column(db.String(500))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    species = db.relationship('Species', back_populates='animals')
    locations = db.relationship('GPSLocation', back_populates='animal', lazy='dynamic')
    
    def to_dict(self, include_species=True):
        data = {
            'animal_id': self.animal_id,
            'name': self.name,
            'tag_number': self.tag_number,
            'age': self.age,
            'sex': self.sex,
            'collar_id': self.collar_id,
            'status': self.status,
            'health_status': self.health_status,
            'created_at': self.created_at.isoformat() if self.created_at else None
        }
        if include_species and self.species:
            data['species'] = self.species.to_dict()
        return data
    
    def get_latest_location(self):
        """Get most recent GPS location"""
        return self.locations.order_by(GPSLocation.timestamp.desc()).first()


class GPSLocation(db.Model):
    __tablename__ = 'gps_locations'
    
    location_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    animal_id = db.Column(db.String(36), db.ForeignKey('animals.animal_id'), nullable=False)
    latitude = db.Column(db.Numeric(10, 8), nullable=False)
    longitude = db.Column(db.Numeric(11, 8), nullable=False)
    altitude = db.Column(db.Numeric(10, 2))
    accuracy = db.Column(db.Numeric(10, 2))
    speed = db.Column(db.Numeric(10, 2))
    heading = db.Column(db.Numeric(5, 2))
    timestamp = db.Column(db.DateTime, nullable=False, index=True)
    location_geom = db.Column(Geometry('POINT', srid=4326))
    battery_level = db.Column(db.Integer)
    temperature = db.Column(db.Numeric(5, 2))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    
    # Relationships
    animal = db.relationship('Animal', back_populates='locations')
    
    def to_dict(self):
        return {
            'location_id': self.location_id,
            'animal_id': self.animal_id,
            'latitude': float(self.latitude) if self.latitude else None,
            'longitude': float(self.longitude) if self.longitude else None,
            'altitude': float(self.altitude) if self.altitude else None,
            'accuracy': float(self.accuracy) if self.accuracy else None,
            'speed': float(self.speed) if self.speed else None,
            'timestamp': self.timestamp.isoformat() if self.timestamp else None,
            'battery_level': self.battery_level
        }


class Geofence(db.Model):
    __tablename__ = 'geofences'
    
    geofence_id = db.Column(db.String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    name = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    boundary = db.Column(Geometry('POLYGON', srid=4326), nullable=False)
    fence_type = db.Column(db.String(50))
    area = db.Column(db.Numeric(15, 2))
    created_by = db.Column(db.String(36), db.ForeignKey('users.user_id'))
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    is_active = db.Column(db.Boolean, default=True)
    
    def to_dict(self):
        return {
            'geofence_id': self.geofence_id,
            'name': self.name,
            'description': self.description,
            'fence_type': self.fence_type,
            'is_active': self.is_active
        }

