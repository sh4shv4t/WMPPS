"""
Wildlife Monitoring and Poaching Prevention System (WMPPS)
Flask Application Factory
"""
from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from flask_migrate import Migrate
from flask_jwt_extended import JWTManager
from flask_cors import CORS
from flask_marshmallow import Marshmallow
from flask_socketio import SocketIO
import redis

# Initialize extensions
db = SQLAlchemy()
migrate = Migrate()
jwt = JWTManager()
ma = Marshmallow()
socketio = SocketIO(cors_allowed_origins="*")
redis_client = None


def create_app(config_name='development'):
    """Application factory pattern"""
    app = Flask(__name__)
    
    # Disable strict slashes globally (allow both /path and /path/)
    app.url_map.strict_slashes = False
    
    # Load configuration
    if config_name == 'production':
        app.config.from_object('app.config.ProductionConfig')
    elif config_name == 'testing':
        app.config.from_object('app.config.TestingConfig')
    else:
        app.config.from_object('app.config.DevelopmentConfig')
    
    # Initialize extensions
    db.init_app(app)
    migrate.init_app(app, db)
    jwt.init_app(app)
    ma.init_app(app)
    socketio.init_app(app)
    CORS(app)
    
    # Initialize Redis
    global redis_client
    redis_client = redis.from_url(app.config['REDIS_URL'])
    
    # Import models to register them with SQLAlchemy
    with app.app_context():
        from app.models.user import User, Role
        from app.models.animal import Animal, Species, GPSLocation
        from app.models.alert import Alert, AlertAssignment, Incident
        from app.models.ranger import Ranger, PatrolLog, Task
    
    # Register blueprints
    from app.controllers.auth_controller import auth_bp
    from app.controllers.animal_controller import animal_bp
    from app.controllers.alert_controller import alert_bp
    from app.controllers.ranger_controller import ranger_bp
    from app.controllers.incident_controller import incident_bp
    from app.controllers.analytics_controller import analytics_bp
    
    app.register_blueprint(auth_bp, url_prefix='/api/v1/auth')
    app.register_blueprint(animal_bp, url_prefix='/api/v1/animals')
    app.register_blueprint(alert_bp, url_prefix='/api/v1/alerts')
    app.register_blueprint(ranger_bp, url_prefix='/api/v1/rangers')
    app.register_blueprint(incident_bp, url_prefix='/api/v1/incidents')
    app.register_blueprint(analytics_bp, url_prefix='/api/v1/analytics')
    
    # Health check endpoint
    @app.route('/health')
    def health_check():
        return {'status': 'healthy', 'service': 'WMPPS API'}, 200
    
    # Root endpoint
    @app.route('/')
    def index():
        return {
            'message': 'Wildlife Monitoring and Poaching Prevention System API',
            'version': '1.0.0',
            'endpoints': {
                'auth': '/api/v1/auth',
                'animals': '/api/v1/animals',
                'alerts': '/api/v1/alerts',
                'rangers': '/api/v1/rangers',
                'incidents': '/api/v1/incidents',
                'analytics': '/api/v1/analytics'
            }
        }, 200
    
    return app

