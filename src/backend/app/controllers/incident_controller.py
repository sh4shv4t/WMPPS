"""
Incident Controller
"""
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from app import db
from app.models.alert import Incident
from datetime import datetime
from sqlalchemy import desc
from geoalchemy2.elements import WKTElement

incident_bp = Blueprint('incidents', __name__)


@incident_bp.route('/', methods=['GET'])
@jwt_required()
def get_incidents():
    """Get all incidents"""
    try:
        status = request.args.get('status')
        incident_type = request.args.get('type')
        limit = request.args.get('limit', 50, type=int)
        
        query = Incident.query
        
        if status:
            query = query.filter_by(status=status)
        if incident_type:
            query = query.filter_by(incident_type=incident_type)
        
        incidents = query.order_by(desc(Incident.reported_at)).limit(limit).all()
        
        return jsonify([incident.to_dict() for incident in incidents]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@incident_bp.route('/<incident_id>', methods=['GET'])
@jwt_required()
def get_incident(incident_id):
    """Get specific incident"""
    try:
        incident = Incident.query.get(incident_id)
        
        if not incident:
            return jsonify({'error': 'Incident not found'}), 404
        
        return jsonify(incident.to_dict()), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@incident_bp.route('/', methods=['POST'])
@jwt_required()
def create_incident():
    """Report new incident"""
    try:
        current_user_id = get_jwt_identity()
        data = request.get_json()
        
        required_fields = ['incident_type', 'title', 'latitude', 'longitude']
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400
        
        # Create point geometry
        point = f"POINT({data['longitude']} {data['latitude']})"
        
        incident = Incident(
            incident_type=data['incident_type'],
            title=data['title'],
            description=data.get('description'),
            location=WKTElement(point, srid=4326),
            location_description=data.get('location_description'),
            reported_by=current_user_id,
            occurred_at=datetime.fromisoformat(data['occurred_at']) if data.get('occurred_at') else datetime.utcnow(),
            severity=data.get('severity', 'medium'),
            related_alert_id=data.get('related_alert_id'),
            suspects_count=data.get('suspects_count', 0),
            weapons_found=data.get('weapons_found', False),
            arrests_made=data.get('arrests_made', 0)
        )
        
        db.session.add(incident)
        db.session.commit()
        
        return jsonify({
            'message': 'Incident reported successfully',
            'incident': incident.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@incident_bp.route('/<incident_id>', methods=['PUT'])
@jwt_required()
def update_incident(incident_id):
    """Update incident"""
    try:
        incident = Incident.query.get(incident_id)
        
        if not incident:
            return jsonify({'error': 'Incident not found'}), 404
        
        data = request.get_json()
        
        # Update allowed fields
        if 'status' in data:
            incident.status = data['status']
        if 'resolution_summary' in data:
            incident.resolution_summary = data['resolution_summary']
        if 'suspects_count' in data:
            incident.suspects_count = data['suspects_count']
        if 'weapons_found' in data:
            incident.weapons_found = data['weapons_found']
        if 'arrests_made' in data:
            incident.arrests_made = data['arrests_made']
        
        if data.get('status') == 'closed':
            incident.closed_at = datetime.utcnow()
        
        db.session.commit()
        
        return jsonify({
            'message': 'Incident updated successfully',
            'incident': incident.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500

