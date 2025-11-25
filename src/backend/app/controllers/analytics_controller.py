"""
Analytics Controller
"""
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required
from app import db
from app.models.alert import Alert, Incident
from app.models.animal import Animal, GPSLocation
from datetime import datetime, timedelta
from sqlalchemy import func, desc

analytics_bp = Blueprint('analytics', __name__)


@analytics_bp.route('/dashboard', methods=['GET'])
@jwt_required()
def get_dashboard_metrics():
    """Get dashboard metrics"""
    try:
        # Count active animals
        active_animals = Animal.query.filter_by(status='active').count()
        
        # Count active alerts (new, assigned, investigating)
        active_alerts = Alert.query.filter(
            Alert.status.in_(['new', 'assigned', 'investigating'])
        ).count()
        
        # Count today's incidents
        today = datetime.utcnow().date()
        today_incidents = Incident.query.filter(
            func.date(Incident.reported_at) == today
        ).count()
        
        # Count rangers on duty
        from app.models.ranger import Ranger
        rangers_on_duty = Ranger.query.filter_by(on_duty=True).count()
        
        # Get recent alerts
        recent_alerts = Alert.query.order_by(desc(Alert.created_at)).limit(10).all()
        
        # Get incidents in last 30 days
        thirty_days_ago = datetime.utcnow() - timedelta(days=30)
        incidents_30d = Incident.query.filter(
            Incident.reported_at >= thirty_days_ago
        ).count()
        
        return jsonify({
            'total_animals': active_animals,
            'active_animals': active_animals,  # Keep for backward compatibility
            'active_alerts': active_alerts,
            'today_incidents': today_incidents,
            'incidents_30d': incidents_30d,
            'rangers_on_duty': rangers_on_duty,
            'recent_alerts': [alert.to_dict() for alert in recent_alerts]
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@analytics_bp.route('/trends', methods=['GET'])
@jwt_required()
def get_trends():
    """Get incident and alert trends"""
    try:
        days = request.args.get('days', 30, type=int)
        start_date = datetime.utcnow() - timedelta(days=days)
        
        # Alerts by day
        alert_trends = db.session.query(
            func.date(Alert.created_at).label('date'),
            func.count(Alert.alert_id).label('count')
        ).filter(
            Alert.created_at >= start_date
        ).group_by(
            func.date(Alert.created_at)
        ).order_by('date').all()
        
        # Incidents by day
        incident_trends = db.session.query(
            func.date(Incident.reported_at).label('date'),
            func.count(Incident.incident_id).label('count')
        ).filter(
            Incident.reported_at >= start_date
        ).group_by(
            func.date(Incident.reported_at)
        ).order_by('date').all()
        
        return jsonify({
            'alerts': [{'date': str(date), 'count': count} for date, count in alert_trends],
            'incidents': [{'date': str(date), 'count': count} for date, count in incident_trends]
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@analytics_bp.route('/movement-patterns', methods=['GET'])
@jwt_required()
def get_movement_patterns():
    """Get animal movement patterns"""
    try:
        animal_id = request.args.get('animal_id')
        days = request.args.get('days', 7, type=int)
        
        if not animal_id:
            return jsonify({'error': 'animal_id required'}), 400
        
        start_date = datetime.utcnow() - timedelta(days=days)
        
        locations = GPSLocation.query.filter(
            GPSLocation.animal_id == animal_id,
            GPSLocation.timestamp >= start_date
        ).order_by(GPSLocation.timestamp).all()
        
        if not locations:
            return jsonify({'message': 'No location data found'}), 404
        
        # Calculate statistics
        total_distance = 0
        avg_speed = sum([float(loc.speed) for loc in locations if loc.speed]) / len(locations) if locations else 0
        
        return jsonify({
            'animal_id': animal_id,
            'period_days': days,
            'total_locations': len(locations),
            'avg_speed_kmh': round(avg_speed, 2),
            'locations': [loc.to_dict() for loc in locations]
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500

