"""
Animal Controller
"""
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required
from app import db
from app.models.animal import Animal, Species, GPSLocation
from datetime import datetime, timedelta
from sqlalchemy import desc

animal_bp = Blueprint('animals', __name__)


@animal_bp.route('/', methods=['GET'])
@jwt_required()
def get_animals():
    """Get all animals"""
    try:
        status = request.args.get('status', 'active')
        species_id = request.args.get('species_id')
        
        query = Animal.query
        
        if status:
            query = query.filter_by(status=status)
        if species_id:
            query = query.filter_by(species_id=species_id)
        
        animals = query.all()
        
        return jsonify([animal.to_dict() for animal in animals]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@animal_bp.route('/<animal_id>', methods=['GET'])
@jwt_required()
def get_animal(animal_id):
    """Get specific animal"""
    try:
        animal = Animal.query.get(animal_id)
        
        if not animal:
            return jsonify({'error': 'Animal not found'}), 404
        
        # Include latest location
        latest_location = animal.get_latest_location()
        
        data = animal.to_dict()
        if latest_location:
            data['latest_location'] = latest_location.to_dict()
        
        return jsonify(data), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@animal_bp.route('/', methods=['POST'])
@jwt_required()
def create_animal():
    """Create new animal"""
    try:
        data = request.get_json()
        
        required_fields = ['species_id', 'name']
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400
        
        animal = Animal(
            species_id=data['species_id'],
            name=data['name'],
            tag_number=data.get('tag_number'),
            age=data.get('age'),
            sex=data.get('sex'),
            collar_id=data.get('collar_id'),
            health_status=data.get('health_status')
        )
        
        db.session.add(animal)
        db.session.commit()
        
        return jsonify({
            'message': 'Animal created successfully',
            'animal': animal.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@animal_bp.route('/<animal_id>/locations', methods=['GET'])
@jwt_required()
def get_animal_locations(animal_id):
    """Get animal location history"""
    try:
        animal = Animal.query.get(animal_id)
        
        if not animal:
            return jsonify({'error': 'Animal not found'}), 404
        
        # Get date range from query params
        days = request.args.get('days', 7, type=int)
        limit = request.args.get('limit', 100, type=int)
        
        start_date = datetime.utcnow() - timedelta(days=days)
        
        locations = GPSLocation.query.filter(
            GPSLocation.animal_id == animal_id,
            GPSLocation.timestamp >= start_date
        ).order_by(desc(GPSLocation.timestamp)).limit(limit).all()
        
        return jsonify({
            'animal_id': animal_id,
            'animal_name': animal.name,
            'locations': [loc.to_dict() for loc in locations],
            'count': len(locations)
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@animal_bp.route('/locations', methods=['POST'])
@jwt_required()
def add_location():
    """Add GPS location (typically from GPS collar)"""
    try:
        data = request.get_json()
        
        required_fields = ['animal_id', 'latitude', 'longitude', 'timestamp']
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400
        
        # Validate animal exists
        animal = Animal.query.get(data['animal_id'])
        if not animal:
            return jsonify({'error': 'Animal not found'}), 404
        
        # Create location
        location = GPSLocation(
            animal_id=data['animal_id'],
            latitude=data['latitude'],
            longitude=data['longitude'],
            altitude=data.get('altitude'),
            accuracy=data.get('accuracy'),
            speed=data.get('speed'),
            heading=data.get('heading'),
            timestamp=datetime.fromisoformat(data['timestamp'].replace('Z', '+00:00')),
            battery_level=data.get('battery_level'),
            temperature=data.get('temperature')
        )
        
        db.session.add(location)
        db.session.commit()
        
        return jsonify({
            'message': 'Location recorded successfully',
            'location': location.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@animal_bp.route('/species', methods=['GET'])
@jwt_required()
def get_species():
    """Get all species"""
    try:
        species = Species.query.all()
        return jsonify([s.to_dict() for s in species]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

