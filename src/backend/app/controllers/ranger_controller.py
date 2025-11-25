"""
Ranger Controller
"""
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from app import db
from app.models.ranger import Ranger, PatrolLog, Task
from app.models.user import User
from datetime import datetime
from geoalchemy2.elements import WKTElement

ranger_bp = Blueprint('rangers', __name__)


@ranger_bp.route('/', methods=['GET'])
@jwt_required()
def get_rangers():
    """Get all rangers"""
    try:
        on_duty = request.args.get('on_duty')
        
        query = Ranger.query
        
        if on_duty is not None:
            on_duty_bool = on_duty.lower() == 'true'
            query = query.filter_by(on_duty=on_duty_bool)
        
        rangers = query.all()
        
        return jsonify([ranger.to_dict() for ranger in rangers]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/patrols', methods=['GET'])
@jwt_required()
def get_all_patrols():
    """Get all patrol logs"""
    try:
        limit = request.args.get('limit', 50, type=int)
        
        patrols = PatrolLog.query.order_by(PatrolLog.start_time.desc()).limit(limit).all()
        
        return jsonify([patrol.to_dict() for patrol in patrols]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/<ranger_id>', methods=['GET'])
@jwt_required()
def get_ranger(ranger_id):
    """Get specific ranger"""
    try:
        ranger = Ranger.query.get(ranger_id)
        
        if not ranger:
            return jsonify({'error': 'Ranger not found'}), 404
        
        return jsonify(ranger.to_dict()), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/<ranger_id>/location', methods=['PUT'])
@jwt_required()
def update_ranger_location(ranger_id):
    """Update ranger's current location"""
    try:
        current_user_id = get_jwt_identity()
        
        ranger = Ranger.query.filter_by(ranger_id=ranger_id, user_id=current_user_id).first()
        
        if not ranger:
            return jsonify({'error': 'Ranger not found or unauthorized'}), 404
        
        data = request.get_json()
        
        if not data.get('latitude') or not data.get('longitude'):
            return jsonify({'error': 'Latitude and longitude required'}), 400
        
        # Update location
        point = f"POINT({data['longitude']} {data['latitude']})"
        ranger.current_location = WKTElement(point, srid=4326)
        ranger.last_location_update = datetime.utcnow()
        
        db.session.commit()
        
        return jsonify({
            'message': 'Location updated successfully',
            'ranger_id': ranger_id,
            'last_update': ranger.last_location_update.isoformat()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/<ranger_id>/status', methods=['PUT'])
@jwt_required()
def update_ranger_status(ranger_id):
    """Update ranger's availability status"""
    try:
        current_user_id = get_jwt_identity()
        
        ranger = Ranger.query.filter_by(ranger_id=ranger_id, user_id=current_user_id).first()
        
        if not ranger:
            return jsonify({'error': 'Ranger not found or unauthorized'}), 404
        
        data = request.get_json()
        
        if 'availability_status' in data:
            ranger.availability_status = data['availability_status']
        
        if 'on_duty' in data:
            ranger.on_duty = data['on_duty']
        
        db.session.commit()
        
        return jsonify({
            'message': 'Status updated successfully',
            'ranger': ranger.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/<ranger_id>/patrol', methods=['POST'])
@jwt_required()
def start_patrol(ranger_id):
    """Start a patrol"""
    try:
        current_user_id = get_jwt_identity()
        
        ranger = Ranger.query.filter_by(ranger_id=ranger_id, user_id=current_user_id).first()
        
        if not ranger:
            return jsonify({'error': 'Ranger not found or unauthorized'}), 404
        
        data = request.get_json()
        
        patrol_log = PatrolLog(
            ranger_id=ranger_id,
            start_time=datetime.utcnow(),
            notes=data.get('notes')
        )
        
        ranger.availability_status = 'on_patrol'
        ranger.on_duty = True
        
        db.session.add(patrol_log)
        db.session.commit()
        
        return jsonify({
            'message': 'Patrol started successfully',
            'patrol_log': patrol_log.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@ranger_bp.route('/<ranger_id>/tasks', methods=['GET'])
@jwt_required()
def get_ranger_tasks(ranger_id):
    """Get tasks assigned to ranger"""
    try:
        ranger = Ranger.query.get(ranger_id)
        
        if not ranger:
            return jsonify({'error': 'Ranger not found'}), 404
        
        status = request.args.get('status', 'pending')
        
        tasks = Task.query.filter_by(
            assigned_to=ranger.user_id,
            status=status
        ).all()
        
        return jsonify([task.to_dict() for task in tasks]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

