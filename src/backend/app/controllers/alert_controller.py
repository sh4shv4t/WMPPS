"""
Alert Controller
"""
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from app import db
from app.models.alert import Alert, AlertAssignment
from datetime import datetime
from sqlalchemy import desc
from geoalchemy2.elements import WKTElement

alert_bp = Blueprint('alerts', __name__)


@alert_bp.route('/', methods=['GET'])
@jwt_required()
def get_alerts():
    """Get all alerts"""
    try:
        status = request.args.get('status')
        priority = request.args.get('priority')
        alert_type = request.args.get('type')
        limit = request.args.get('limit', 50, type=int)
        
        query = Alert.query
        
        if status:
            query = query.filter_by(status=status)
        if priority:
            query = query.filter_by(priority=priority)
        if alert_type:
            query = query.filter_by(alert_type=alert_type)
        
        alerts = query.order_by(desc(Alert.created_at)).limit(limit).all()
        
        return jsonify([alert.to_dict() for alert in alerts]), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/<alert_id>', methods=['GET'])
@jwt_required()
def get_alert(alert_id):
    """Get specific alert"""
    try:
        alert = Alert.query.get(alert_id)
        
        if not alert:
            return jsonify({'error': 'Alert not found'}), 404
        
        data = alert.to_dict()
        
        # Include assignments
        assignments = alert.assignments.all()
        if assignments:
            data['assignments'] = [a.to_dict() for a in assignments]
        
        return jsonify(data), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/', methods=['POST'])
@jwt_required()
def create_alert():
    """Create new alert"""
    try:
        data = request.get_json()
        
        required_fields = ['alert_type', 'priority', 'latitude', 'longitude']
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400
        
        # Create point geometry
        point = f"POINT({data['longitude']} {data['latitude']})"
        
        alert = Alert(
            alert_type=data['alert_type'],
            priority=data['priority'],
            location=WKTElement(point, srid=4326),
            location_description=data.get('location_description'),
            description=data.get('description'),
            source_type=data.get('source_type'),
            source_id=data.get('source_id'),
            metadata=data.get('metadata', {})
        )
        
        db.session.add(alert)
        db.session.commit()
        
        # TODO: Trigger notification service
        
        return jsonify({
            'message': 'Alert created successfully',
            'alert': alert.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/<alert_id>', methods=['PUT'])
@jwt_required()
def update_alert(alert_id):
    """Update alert"""
    try:
        alert = Alert.query.get(alert_id)
        
        if not alert:
            return jsonify({'error': 'Alert not found'}), 404
        
        data = request.get_json()
        
        # Update allowed fields
        if 'status' in data:
            alert.status = data['status']
        if 'resolution_notes' in data:
            alert.resolution_notes = data['resolution_notes']
        
        if data.get('status') == 'resolved':
            alert.resolved_at = datetime.utcnow()
        
        db.session.commit()
        
        return jsonify({
            'message': 'Alert updated successfully',
            'alert': alert.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/<alert_id>/assign', methods=['POST'])
@jwt_required()
def assign_alert(alert_id):
    """Assign alert to ranger"""
    try:
        alert = Alert.query.get(alert_id)
        
        if not alert:
            return jsonify({'error': 'Alert not found'}), 404
        
        data = request.get_json()
        
        if not data.get('ranger_id'):
            return jsonify({'error': 'Ranger ID required'}), 400
        
        current_user_id = get_jwt_identity()
        
        assignment = AlertAssignment(
            alert_id=alert_id,
            ranger_id=data['ranger_id'],
            assigned_by=current_user_id
        )
        
        alert.status = 'assigned'
        
        db.session.add(assignment)
        db.session.commit()
        
        # TODO: Send notification to ranger
        
        return jsonify({
            'message': 'Alert assigned successfully',
            'assignment': assignment.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/<alert_id>/accept', methods=['POST'])
@jwt_required()
def accept_alert(alert_id):
    """Ranger accepts alert assignment"""
    try:
        current_user_id = get_jwt_identity()
        
        assignment = AlertAssignment.query.filter_by(
            alert_id=alert_id,
            ranger_id=current_user_id,
            status='pending'
        ).first()
        
        if not assignment:
            return jsonify({'error': 'Assignment not found'}), 404
        
        assignment.status = 'accepted'
        assignment.accepted_at = datetime.utcnow()
        
        alert = Alert.query.get(alert_id)
        alert.status = 'investigating'
        alert.acknowledged_at = datetime.utcnow()
        
        db.session.commit()
        
        return jsonify({
            'message': 'Alert accepted successfully',
            'assignment': assignment.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500


@alert_bp.route('/statistics', methods=['GET'])
@jwt_required()
def get_statistics():
    """Get alert statistics"""
    try:
        from sqlalchemy import func
        
        # Count by status
        status_counts = db.session.query(
            Alert.status,
            func.count(Alert.alert_id)
        ).group_by(Alert.status).all()
        
        # Count by priority
        priority_counts = db.session.query(
            Alert.priority,
            func.count(Alert.alert_id)
        ).group_by(Alert.priority).all()
        
        # Count by type
        type_counts = db.session.query(
            Alert.alert_type,
            func.count(Alert.alert_id)
        ).group_by(Alert.alert_type).all()
        
        return jsonify({
            'by_status': {status: count for status, count in status_counts},
            'by_priority': {priority: count for priority, count in priority_counts},
            'by_type': {atype: count for atype, count in type_counts}
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

