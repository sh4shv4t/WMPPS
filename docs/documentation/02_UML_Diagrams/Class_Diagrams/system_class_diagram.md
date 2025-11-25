# Class Diagrams - Wildlife Monitoring and Poaching Prevention System

## 1. Complete System Class Diagram

```plantuml
@startuml
skinparam classAttributeIconSize 0

' User Management Classes
class User {
  - user_id: UUID
  - email: String
  - password_hash: String
  - full_name: String
  - contact_number: String
  - role_id: Integer
  - status: Enum
  - created_at: Timestamp
  - last_login: Timestamp
  + authenticate(password: String): Boolean
  + update_profile(data: Dict): void
  + reset_password(): void
  + has_permission(permission: String): Boolean
}

class Role {
  - role_id: Integer
  - role_name: String
  - description: String
  + assign_permission(permission: Permission): void
  + remove_permission(permission: Permission): void
}

class Permission {
  - permission_id: Integer
  - permission_name: String
  - resource: String
  - action: String
}

class AuditLog {
  - log_id: UUID
  - user_id: UUID
  - action: String
  - resource: String
  - timestamp: Timestamp
  - ip_address: String
  - details: JSON
  + create_log(user: User, action: String): void
}

' Wildlife Tracking Classes
class Animal {
  - animal_id: UUID
  - species_id: Integer
  - name: String
  - age: Integer
  - sex: Enum
  - collar_id: String
  - health_status: String
  - status: Enum
  - created_at: Timestamp
  + get_current_location(): GPSLocation
  + get_movement_history(start: Date, end: Date): List<GPSLocation>
  + is_in_boundary(boundary: Geofence): Boolean
  + update_status(status: Enum): void
}

class Species {
  - species_id: Integer
  - common_name: String
  - scientific_name: String
  - conservation_status: String
  - description: Text
  + get_population_count(): Integer
}

class GPSLocation {
  - location_id: UUID
  - animal_id: UUID
  - latitude: Float
  - longitude: Float
  - altitude: Float
  - accuracy: Float
  - speed: Float
  - timestamp: Timestamp
  - location_geom: Point
  + calculate_distance(other: GPSLocation): Float
  + is_valid(): Boolean
}

class Geofence {
  - geofence_id: UUID
  - name: String
  - boundary: Polygon
  - fence_type: Enum
  - created_by: UUID
  - created_at: Timestamp
  + contains_point(location: Point): Boolean
  + get_animals_inside(): List<Animal>
}

' Alert Management Classes
class Alert {
  - alert_id: UUID
  - alert_type: Enum
  - priority: Enum
  - status: Enum
  - location: Point
  - description: Text
  - source_type: String
  - source_id: UUID
  - created_at: Timestamp
  - resolved_at: Timestamp
  + assign_to_ranger(ranger: Ranger): void
  + update_status(status: Enum): void
  + escalate(): void
  + resolve(resolution: Resolution): void
  + calculate_priority(): Enum
}

class AlertAssignment {
  - assignment_id: UUID
  - alert_id: UUID
  - ranger_id: UUID
  - assigned_by: UUID
  - assigned_at: Timestamp
  - accepted_at: Timestamp
  - status: Enum
  + accept(): void
  + decline(reason: String): void
}

class Notification {
  - notification_id: UUID
  - user_id: UUID
  - alert_id: UUID
  - channel: Enum
  - message: Text
  - sent_at: Timestamp
  - delivered: Boolean
  + send(): Boolean
  + mark_as_read(): void
}

' Ranger Management Classes
class Ranger {
  - ranger_id: UUID
  - user_id: UUID
  - badge_number: String
  - assigned_area: Polygon
  - current_location: Point
  - availability_status: Enum
  - on_duty: Boolean
  + update_location(location: Point): void
  + get_nearby_alerts(radius: Float): List<Alert>
  + start_patrol(route: PatrolRoute): void
  + end_patrol(): void
}

class PatrolRoute {
  - route_id: UUID
  - name: String
  - waypoints: LineString
  - estimated_duration: Integer
  - created_by: UUID
  - created_at: Timestamp
  + calculate_distance(): Float
  + optimize_route(): void
}

class PatrolLog {
  - log_id: UUID
  - ranger_id: UUID
  - route_id: UUID
  - start_time: Timestamp
  - end_time: Timestamp
  - locations: List<Point>
  - observations: Text
  - photos: List<String>
  + add_observation(obs: String, location: Point): void
  + upload_photo(photo: File): void
  + calculate_duration(): Integer
}

class Task {
  - task_id: UUID
  - title: String
  - description: Text
  - assigned_to: UUID
  - assigned_by: UUID
  - priority: Enum
  - status: Enum
  - due_date: Date
  - location: Point
  + assign_to_ranger(ranger: Ranger): void
  + mark_complete(): void
  + is_overdue(): Boolean
}

' Incident Management Classes
class Incident {
  - incident_id: UUID
  - incident_type: Enum
  - location: Point
  - reported_by: UUID
  - reported_at: Timestamp
  - severity: Enum
  - status: Enum
  - description: Text
  - evidence: List<Evidence>
  - related_alert_id: UUID
  + add_evidence(evidence: Evidence): void
  + update_status(status: Enum): void
  + generate_report(): Report
}

class Evidence {
  - evidence_id: UUID
  - incident_id: UUID
  - evidence_type: Enum
  - file_path: String
  - description: Text
  - collected_by: UUID
  - collected_at: Timestamp
  + upload_file(file: File): String
  + get_file_url(): String
}

' Camera Trap Classes
class CameraTrap {
  - camera_id: UUID
  - camera_model: String
  - location: Point
  - installation_date: Date
  - battery_level: Integer
  - status: Enum
  - last_communication: Timestamp
  + get_images(start: Date, end: Date): List<CameraImage>
  + check_health(): Dict
  + update_battery_level(level: Integer): void
}

class CameraImage {
  - image_id: UUID
  - camera_id: UUID
  - file_path: String
  - thumbnail_path: String
  - captured_at: Timestamp
  - uploaded_at: Timestamp
  - processed: Boolean
  - detections: List<Detection>
  + analyze(): List<Detection>
  + get_url(): String
}

class Detection {
  - detection_id: UUID
  - image_id: UUID
  - detection_type: Enum
  - species_id: Integer
  - confidence: Float
  - bounding_box: JSON
  - created_at: Timestamp
  + is_human(): Boolean
  + is_weapon(): Boolean
  + is_vehicle(): Boolean
}

' Analytics Classes
class Report {
  - report_id: UUID
  - report_type: String
  - title: String
  - generated_by: UUID
  - generated_at: Timestamp
  - date_range_start: Date
  - date_range_end: Date
  - filters: JSON
  - file_path: String
  - format: Enum
  + generate(): void
  + export(format: Enum): String
}

class Analytics {
  <<Service>>
  + calculate_movement_patterns(animal: Animal, period: DateRange): Dict
  + identify_hotspots(incidents: List<Incident>): List<Hotspot>
  + predict_risk_areas(date: Date): List<RiskArea>
  + generate_trend_analysis(metric: String, period: DateRange): Dict
}

class Hotspot {
  - hotspot_id: UUID
  - location: Point
  - radius: Float
  - incident_count: Integer
  - risk_level: Enum
  - period: DateRange
  + get_incidents(): List<Incident>
}

' Configuration Classes
class SystemConfig {
  - config_key: String
  - config_value: String
  - data_type: String
  - description: Text
  - updated_by: UUID
  - updated_at: Timestamp
  + get_value(): Any
  + set_value(value: Any): void
}

' Relationships

' User Management
User "1" -- "1" Role
Role "1" -- "*" Permission : has >
User "1" -- "*" AuditLog : performs >

' Wildlife Tracking
Animal "*" -- "1" Species
Animal "1" -- "*" GPSLocation : has >
Animal "*" -- "*" Geofence : monitored by >

' Alert Management
Alert "1" -- "*" AlertAssignment
Alert "1" -- "*" Notification
AlertAssignment "*" -- "1" Ranger

' Ranger Management
Ranger "1" -- "1" User : is a >
Ranger "1" -- "*" PatrolLog : creates >
PatrolLog "*" -- "1" PatrolRoute : follows >
Ranger "*" -- "*" Task : assigned >

' Incident Management
Incident "1" -- "*" Evidence
Incident "*" -- "0..1" Alert : triggered by >
Incident "1" -- "1" Ranger : reported by >

' Camera Trap
CameraTrap "1" -- "*" CameraImage : captures >
CameraImage "1" -- "*" Detection : contains >
Detection "*" -- "0..1" Species : identifies >
Detection "*" -- "0..1" Alert : generates >

' Analytics
Report "*" -- "1" User : generated by >
Hotspot "*" -- "*" Incident : contains >

@enduml
```

## 2. User Management Class Diagram (Detailed)

```plantuml
@startuml

class User {
  - user_id: UUID {PK}
  - email: String {unique, not null}
  - password_hash: String {not null}
  - full_name: String
  - contact_number: String
  - role_id: Integer {FK}
  - status: Enum(Active, Inactive, Suspended)
  - profile_image: String
  - preferences: JSON
  - created_at: Timestamp
  - updated_at: Timestamp
  - last_login: Timestamp
  - failed_login_attempts: Integer
  - locked_until: Timestamp
  --
  + authenticate(password: String): Boolean
  + update_profile(data: Dict): Boolean
  + change_password(old: String, new: String): Boolean
  + reset_password(): String
  + has_permission(permission: String): Boolean
  + lock_account(): void
  + unlock_account(): void
  + increment_failed_login(): void
  + reset_failed_login(): void
}

class Role {
  - role_id: Integer {PK}
  - role_name: String {unique, not null}
  - description: String
  - is_active: Boolean
  - created_at: Timestamp
  --
  + assign_permission(permission: Permission): Boolean
  + remove_permission(permission: Permission): Boolean
  + get_permissions(): List<Permission>
  + has_permission(permission: Permission): Boolean
}

class Permission {
  - permission_id: Integer {PK}
  - permission_name: String {unique, not null}
  - resource: String {not null}
  - action: Enum(Create, Read, Update, Delete, Execute)
  - description: String
  --
  + matches(resource: String, action: String): Boolean
}

class RolePermission {
  - role_id: Integer {FK, PK}
  - permission_id: Integer {FK, PK}
  - granted_at: Timestamp
  - granted_by: UUID {FK}
}

class Session {
  - session_id: UUID {PK}
  - user_id: UUID {FK}
  - token: String {unique, not null}
  - ip_address: String
  - user_agent: String
  - created_at: Timestamp
  - expires_at: Timestamp
  - last_activity: Timestamp
  - is_active: Boolean
  --
  + validate(): Boolean
  + refresh(): Boolean
  + invalidate(): void
  + is_expired(): Boolean
}

class AuditLog {
  - log_id: UUID {PK}
  - user_id: UUID {FK}
  - action: String {not null}
  - resource: String
  - resource_id: String
  - timestamp: Timestamp {not null}
  - ip_address: String
  - user_agent: String
  - changes: JSON
  - result: Enum(Success, Failure)
  --
  + create_log(user: User, action: String, resource: String): AuditLog
  + get_user_activity(user: User, period: DateRange): List<AuditLog>
}

User "1" -- "1" Role
Role "1" -- "*" RolePermission
Permission "1" -- "*" RolePermission
User "1" -- "*" Session
User "1" -- "*" AuditLog

@enduml
```

## 3. Wildlife Tracking Class Diagram (Detailed)

```plantuml
@startuml

class Animal {
  - animal_id: UUID {PK}
  - species_id: Integer {FK}
  - name: String
  - tag_number: String {unique}
  - age: Integer
  - sex: Enum(Male, Female, Unknown)
  - collar_id: String {unique}
  - weight: Float
  - health_status: String
  - status: Enum(Active, Inactive, Deceased, Relocated)
  - notes: Text
  - photo: String
  - created_at: Timestamp
  - updated_at: Timestamp
  --
  + get_current_location(): GPSLocation
  + get_movement_history(start: Date, end: Date): List<GPSLocation>
  + calculate_distance_traveled(period: DateRange): Float
  + is_in_boundary(boundary: Geofence): Boolean
  + get_speed(): Float
  + update_status(status: Enum): void
  + attach_collar(collar_id: String): void
  + remove_collar(): void
}

class Species {
  - species_id: Integer {PK}
  - common_name: String {not null}
  - scientific_name: String {unique}
  - conservation_status: Enum(LC, NT, VU, EN, CR, EW, EX)
  - description: Text
  - average_lifespan: Integer
  - average_weight: Float
  - habitat: String
  - photo: String
  --
  + get_population_count(): Integer
  + get_animals(): List<Animal>
}

class GPSLocation {
  - location_id: UUID {PK}
  - animal_id: UUID {FK}
  - latitude: Float {not null}
  - longitude: Float {not null}
  - altitude: Float
  - accuracy: Float
  - speed: Float
  - heading: Float
  - timestamp: Timestamp {not null, indexed}
  - location_geom: Point {spatial index}
  - battery_level: Integer
  - temperature: Float
  --
  + calculate_distance(other: GPSLocation): Float
  + is_valid(): Boolean
  + to_geojson(): Dict
}

class Geofence {
  - geofence_id: UUID {PK}
  - name: String {not null}
  - description: Text
  - boundary: Polygon {spatial index}
  - fence_type: Enum(Reserve, Danger, Corridor, Study)
  - area: Float
  - perimeter: Float
  - created_by: UUID {FK}
  - created_at: Timestamp
  - is_active: Boolean
  --
  + contains_point(location: Point): Boolean
  + get_animals_inside(): List<Animal>
  + get_boundary_violations(period: DateRange): List<BoundaryViolation>
  + calculate_area(): Float
  + to_geojson(): Dict
}

class BoundaryViolation {
  - violation_id: UUID {PK}
  - animal_id: UUID {FK}
  - geofence_id: UUID {FK}
  - location: Point
  - timestamp: Timestamp
  - alert_generated: Boolean
  - alert_id: UUID {FK}
  --
  + generate_alert(): Alert
}

class GPSCollar {
  - collar_id: String {PK}
  - model: String
  - manufacturer: String
  - serial_number: String {unique}
  - battery_capacity: Integer
  - current_battery: Integer
  - transmission_frequency: Integer
  - status: Enum(Active, Inactive, Maintenance, Lost)
  - deployment_date: Date
  - last_communication: Timestamp
  - firmware_version: String
  --
  + get_battery_percentage(): Float
  + is_operational(): Boolean
  + estimate_battery_life(): Integer
  + send_configuration(config: Dict): Boolean
}

Animal "*" -- "1" Species
Animal "1" -- "*" GPSLocation : transmits >
Animal "0..1" -- "0..1" GPSCollar : wears >
Animal "*" -- "*" Geofence : monitored by >
Geofence "1" -- "*" BoundaryViolation : detects >
Animal "1" -- "*" BoundaryViolation : causes >

@enduml
```

## 4. Alert and Incident Management Class Diagram

```plantuml
@startuml

class Alert {
  - alert_id: UUID {PK}
  - alert_type: Enum(Gunshot, HumanDetection, GeofenceBreach, MovementAnomaly, CameraFailure)
  - priority: Enum(Critical, High, Medium, Low)
  - status: Enum(New, Assigned, Investigating, Resolved, FalseAlarm, Escalated)
  - location: Point {spatial index}
  - location_description: String
  - description: Text
  - source_type: Enum(Camera, Acoustic, GPS, Manual)
  - source_id: UUID
  - metadata: JSON
  - created_at: Timestamp {indexed}
  - acknowledged_at: Timestamp
  - resolved_at: Timestamp
  - resolution_notes: Text
  --
  + assign_to_ranger(ranger: Ranger): AlertAssignment
  + update_status(status: Enum, notes: String): void
  + escalate(reason: String): void
  + resolve(resolution: Resolution): void
  + calculate_priority(): Enum
  + get_nearest_rangers(count: Integer): List<Ranger>
  + get_response_time(): Integer
}

class AlertAssignment {
  - assignment_id: UUID {PK}
  - alert_id: UUID {FK}
  - ranger_id: UUID {FK}
  - assigned_by: UUID {FK}
  - assigned_at: Timestamp
  - accepted_at: Timestamp
  - declined_at: Timestamp
  - status: Enum(Pending, Accepted, Declined, Cancelled)
  - decline_reason: String
  --
  + accept(): void
  + decline(reason: String): void
  + cancel(): void
  + get_response_time(): Integer
}

class Notification {
  - notification_id: UUID {PK}
  - user_id: UUID {FK}
  - alert_id: UUID {FK}
  - channel: Enum(SMS, Email, Push, InApp)
  - recipient: String
  - message: Text
  - sent_at: Timestamp
  - delivered_at: Timestamp
  - read_at: Timestamp
  - delivery_status: Enum(Pending, Sent, Delivered, Failed, Read)
  - error_message: String
  --
  + send(): Boolean
  + mark_as_delivered(): void
  + mark_as_read(): void
  + retry_send(): Boolean
}

class Incident {
  - incident_id: UUID {PK}
  - incident_type: Enum(Poaching, IntrusionAttempt, AnimalInjury, PropertyDamage, Other)
  - location: Point {spatial index}
  - reported_by: UUID {FK}
  - reported_at: Timestamp
  - occurred_at: Timestamp
  - severity: Enum(Critical, High, Medium, Low)
  - status: Enum(Reported, Investigating, Resolved, Closed)
  - title: String
  - description: Text
  - related_alert_id: UUID {FK}
  - animals_involved: Array<UUID>
  - suspects_count: Integer
  - weapons_found: Boolean
  - arrests_made: Integer
  - resolution_summary: Text
  - closed_at: Timestamp
  --
  + add_evidence(evidence: Evidence): void
  + update_status(status: Enum): void
  + generate_report(): Report
  + link_alert(alert: Alert): void
  + link_animal(animal: Animal): void
}

class Evidence {
  - evidence_id: UUID {PK}
  - incident_id: UUID {FK}
  - evidence_type: Enum(Photo, Video, Audio, Document, Physical)
  - file_path: String
  - file_name: String
  - file_size: Integer
  - mime_type: String
  - description: Text
  - location: Point
  - collected_by: UUID {FK}
  - collected_at: Timestamp
  - chain_of_custody: JSON
  --
  + upload_file(file: File): String
  + get_file_url(): String
  + add_custody_entry(handler: User, action: String): void
  + validate_integrity(): Boolean
}

class Resolution {
  - resolution_id: UUID {PK}
  - alert_id: UUID {FK}
  - incident_id: UUID {FK}
  - resolution_type: Enum(ThreatNeutralized, FalseAlarm, AnimalRecovered, SuspectApprehended, OngoingInvestigation)
  - summary: Text
  - actions_taken: Text
  - outcome: String
  - resolved_by: UUID {FK}
  - resolved_at: Timestamp
  --
  + create_for_alert(alert: Alert, type: Enum): Resolution
  + create_for_incident(incident: Incident, type: Enum): Resolution
}

Alert "1" -- "*" AlertAssignment
Alert "1" -- "*" Notification
Alert "0..1" -- "0..1" Incident : triggers >
Incident "1" -- "*" Evidence
Alert "0..1" -- "0..1" Resolution
Incident "0..1" -- "0..1" Resolution

@enduml
```

## 5. Camera Trap Management Class Diagram

```plantuml
@startuml

class CameraTrap {
  - camera_id: UUID {PK}
  - camera_name: String
  - camera_model: String
  - serial_number: String {unique}
  - location: Point {spatial index}
  - location_description: String
  - installation_date: Date
  - battery_level: Integer
  - storage_capacity: Integer
  - storage_used: Integer
  - status: Enum(Active, Inactive, Maintenance, Lost, Damaged)
  - last_communication: Timestamp
  - firmware_version: String
  - configuration: JSON
  - installed_by: UUID {FK}
  --
  + get_images(start: Date, end: Date): List<CameraImage>
  + check_health(): Dict
  + update_battery_level(level: Integer): void
  + update_storage_used(bytes: Integer): void
  + is_operational(): Boolean
  + get_capture_rate(period: DateRange): Float
  + needs_maintenance(): Boolean
}

class CameraImage {
  - image_id: UUID {PK}
  - camera_id: UUID {FK}
  - file_path: String {not null}
  - thumbnail_path: String
  - file_size: Integer
  - resolution: String
  - captured_at: Timestamp {indexed}
  - uploaded_at: Timestamp
  - processed: Boolean
  - processing_status: Enum(Pending, Processing, Completed, Failed)
  - metadata: JSON
  - temperature: Float
  - humidity: Float
  --
  + analyze(): List<Detection>
  + get_url(): String
  + get_thumbnail_url(): String
  + generate_thumbnail(): String
  + extract_exif(): Dict
}

class Detection {
  - detection_id: UUID {PK}
  - image_id: UUID {FK}
  - detection_type: Enum(Animal, Human, Vehicle, Weapon, Unknown)
  - species_id: Integer {FK, nullable}
  - confidence: Float {0.0 to 1.0}
  - bounding_box: JSON
  - object_count: Integer
  - classification_model: String
  - created_at: Timestamp
  - verified: Boolean
  - verified_by: UUID {FK, nullable}
  - corrected_species_id: Integer {FK, nullable}
  --
  + is_human(): Boolean
  + is_weapon(): Boolean
  + is_vehicle(): Boolean
  + is_threat(): Boolean
  + generate_alert(): Alert
  + verify(user: User, correct: Boolean): void
}

class AIModel {
  - model_id: UUID {PK}
  - model_name: String
  - model_type: Enum(ObjectDetection, Classification, Tracking)
  - version: String
  - file_path: String
  - accuracy: Float
  - precision: Float
  - recall: Float
  - is_active: Boolean
  - trained_on: Date
  - training_samples: Integer
  - description: Text
  --
  + predict(image: CameraImage): List<Detection>
  + evaluate(test_set: List): Dict
  + get_metrics(): Dict
}

class DetectionFeedback {
  - feedback_id: UUID {PK}
  - detection_id: UUID {FK}
  - user_id: UUID {FK}
  - is_correct: Boolean
  - correct_species_id: Integer {FK, nullable}
  - correct_detection_type: Enum
  - comments: Text
  - created_at: Timestamp
  --
  + improve_model(): void
}

CameraTrap "1" -- "*" CameraImage : captures >
CameraImage "1" -- "*" Detection : contains >
Detection "*" -- "0..1" Species : identifies >
Detection "*" -- "1" AIModel : uses >
Detection "1" -- "*" DetectionFeedback : receives >

@enduml
```

## Class Description Details

### Key Design Patterns Used

1. **MVC (Model-View-Controller)**
   - Models: All entity classes (User, Animal, Alert, etc.)
   - Views: Frontend React components (not shown in class diagram)
   - Controllers: Service classes handling business logic

2. **Repository Pattern**
   - Each model class has corresponding repository for data access
   - Abstracts database operations

3. **Factory Pattern**
   - Used for creating different types of alerts
   - Used for notification creation

4. **Strategy Pattern**
   - Different alert priority calculation strategies
   - Different detection algorithms

5. **Observer Pattern**
   - Alert notifications to multiple rangers
   - Real-time location updates

### Class Relationships Legend

- **Association** (—): General relationship between classes
- **Aggregation** (◇—): Whole-part relationship (part can exist independently)
- **Composition** (◆—): Strong whole-part relationship (part cannot exist without whole)
- **Inheritance** (◁—): IS-A relationship
- **Dependency** (⋯>): One class uses another
- **Multiplicity**: 
  - `1`: Exactly one
  - `*`: Zero or more
  - `0..1`: Zero or one
  - `1..*`: One or more

---

**End of Class Diagrams**

