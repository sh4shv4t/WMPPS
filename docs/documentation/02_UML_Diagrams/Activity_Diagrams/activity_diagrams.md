# Activity Diagrams - Wildlife Monitoring and Poaching Prevention System

## 1. Alert Handling Workflow Activity Diagram

```plantuml
@startuml
|System|
start
:Alert Triggered;
note right
  Sources:
  - Camera trap detection
  - Gunshot acoustic sensor
  - Geofence breach
  - Manual ranger report
end note

:Create Alert Record;
:Extract Location Data;

:Calculate Alert Priority;
if (Priority Level?) then (Critical)
  :Set Priority = CRITICAL;
  :Set Response Time = 5 min;
elseif (High) 
  :Set Priority = HIGH;
  :Set Response Time = 15 min;
elseif (Medium)
  :Set Priority = MEDIUM;
  :Set Response Time = 30 min;
else (Low)
  :Set Priority = LOW;
  :Set Response Time = 60 min;
endif

:Find Nearest Rangers (10km radius);

if (Rangers Available?) then (yes)
  
  |Notification_System|
  fork
    :Send SMS to Rangers;
  fork again
    :Send Push Notifications;
  fork again
    :Send Email Alerts;
  fork again
    :Update Dashboard (WebSocket);
  end fork
  
  |Dispatcher|
  :View Alert Queue;
  :Review Alert Details;
  :Select Ranger for Assignment;
  :Assign Alert to Ranger;
  
  |System|
  :Create Alert Assignment Record;
  :Notify Assigned Ranger;
  
  |Ranger|
  :Receive Alert Notification;
  
  if (Accept Assignment?) then (yes)
    :Accept Alert;
    :Update Status to INVESTIGATING;
    
    |System|
    :Start Response Timer;
    :Track Ranger Location;
    
    |Ranger|
    :Navigate to Location;
    :Report Arrival;
    :Investigate Scene;
    
    fork
      :Take Photos;
    fork again
      :Record Observations;
    fork again
      :Collect Evidence;
    end fork
    
    if (Threat Found?) then (yes)
      :Take Action;
      if (Arrest Made?) then (yes)
        :Detain Suspects;
        :Call Law Enforcement;
      else (no)
      endif
      
      |System|
      :Create Incident Record;
      :Link Evidence;
      
    else (false alarm)
      :Mark as False Alarm;
    endif
    
    |Ranger|
    :Submit Resolution Report;
    
    |System|
    :Update Alert Status to RESOLVED;
    :Record Resolution Details;
    :Calculate Response Time;
    :Update Statistics;
    :Notify Dispatcher;
    
  else (decline)
    |System|
    :Mark Assignment as DECLINED;
    :Find Next Available Ranger;
    :Repeat Assignment Process;
  endif
  
else (no rangers available)
  |System|
  :Escalate Alert;
  :Notify All Rangers;
  :Notify Supervisor;
  :Log Escalation;
  
  |Supervisor|
  :Review Escalated Alert;
  :Coordinate Response;
endif

:Close Alert;
:Archive Alert Data;
stop

@enduml
```

## 2. Patrol Planning and Execution Activity Diagram

```plantuml
@startuml
|Conservation_Manager|
start
:Access Patrol Planning Module;

:Review Risk Assessment;
note right
  - Recent incidents
  - Hotspot analysis
  - Seasonal patterns
  - Weather conditions
end note

:Identify High-Risk Areas;
:Select Patrol Type;
note right
  Types:
  - Routine patrol
  - Targeted surveillance
  - Rapid response
  - Investigation
end note

|System|
:Retrieve Map Data;
:Display Conservation Area;
:Highlight Risk Zones;

|Conservation_Manager|
:Define Patrol Route;

fork
  :Add Waypoints;
fork again
  :Set Checkpoints;
fork again
  :Mark POIs (Points of Interest);
end fork

:Estimate Duration;
:Calculate Distance;

if (Route Optimization Needed?) then (yes)
  |System|
  :Run Route Optimization Algorithm;
  :Suggest Optimized Path;
  
  |Conservation_Manager|
  if (Accept Optimized Route?) then (yes)
    :Use Optimized Route;
  else (no)
    :Keep Manual Route;
  endif
else (no)
endif

:Assign Rangers to Patrol;

|System|
:Check Ranger Availability;

if (Rangers Available?) then (yes)
  :Create Patrol Assignment;
  :Set Scheduled Date/Time;
  :Add Instructions & Objectives;
  :Notify Assigned Rangers;
else (no)
  :Show Availability Conflict;
  |Conservation_Manager|
  :Reschedule or Reassign;
  stop
endif

|System|
:Save Patrol Plan;

|Ranger|
:Check-in for Duty;
:Update Availability Status to ON_DUTY;
:Review Patrol Assignment;
:Check Equipment;

fork
  :GPS Device;
fork again
  :Radio;
fork again
  :Camera;
fork again
  :First Aid Kit;
end fork

:Start Patrol;

|System|
:Log Patrol Start Time;
:Begin Location Tracking;

repeat
  |Ranger|
  :Navigate to Next Waypoint;
  
  |System|
  :Update Ranger Location (Every 30s);
  :Display on Dispatcher Map;
  
  |Ranger|
  :Reach Waypoint;
  :Check-in at Checkpoint;
  
  if (Observations?) then (yes)
    fork
      :Animal Sighting;
      :Record Species & Count;
    fork again
      :Signs of Activity;
      :Take Photos;
    fork again
      :Suspicious Evidence;
      :Log GPS Coordinates;
    end fork
    
    :Submit Observation Report;
    
    |System|
    :Store Patrol Log Entry;
  else (no)
  endif
  
  if (Alert Received?) then (yes)
    :Pause Patrol;
    :Respond to Alert;
    note right: See Alert Handling Workflow
    :Resume Patrol;
  else (no)
  endif
  
repeat while (More Waypoints?) is (yes)
->no;

|Ranger|
:Return to Base;
:End Patrol;
:Submit Final Report;

|System|
:Log Patrol End Time;
:Calculate Total Duration;
:Calculate Distance Covered;
:Store Complete Patrol Log;

|Manager|
:Review Patrol Report;
:Analyze Coverage;

if (Issues Found?) then (yes)
  :Plan Follow-up Action;
else (no)
  :Mark as Complete;
endif

stop

@enduml
```

## 3. Incident Reporting and Management Activity Diagram

```plantuml
@startuml
|Ranger|
start
:Discover Incident;
note right
  Discovery methods:
  - During patrol
  - Alert response
  - Camera trap detection
  - Informant tip
end note

:Assess Situation;

if (Scene Safe?) then (yes)
  :Approach Scene;
else (no)
  :Request Backup;
  :Wait at Safe Distance;
  |System|
  :Send Backup Request Alert;
  |Other_Rangers|
  :Respond to Backup Request;
  |Ranger|
  :Wait for Backup Arrival;
endif

:Secure Scene;

|Ranger|
:Initial Assessment;

fork
  :Count Casualties;
fork again
  :Identify Threat Level;
fork again
  :Note Time of Discovery;
end fork

:Create Incident Report;

|System|
:Generate Incident ID;
:Record Timestamp & Location;

|Ranger|
:Select Incident Type;
note right
  Types:
  - Poaching (confirmed)
  - Poaching attempt
  - Animal injury
  - Trap found
  - Human intrusion
  - Vandalism
  - Other
end note

:Set Severity Level;

if (Emergency Services Needed?) then (yes)
  fork
    :Call Veterinarian;
  fork again
    :Call Police;
  fork again
    :Call Medical Services;
  end fork
  
  |System|
  :Log Emergency Response;
else (no)
endif

|Ranger|
:Collect Physical Evidence;

repeat
  if (Evidence Type?) then (photo)
    :Take Photographs;
    :Multiple Angles;
    :Close-ups of Details;
  elseif (physical)
    :Collect Physical Items;
    :Tag Evidence;
    :Maintain Chain of Custody;
  elseif (witness)
    :Record Witness Statement;
    :Get Contact Information;
  else (trace)
    :Document Tracks/Traces;
    :Measure & Photograph;
  endif
  
  :Upload Evidence to System;
  
  |System|
  :Store Evidence File;
  :Link to Incident;
  :Generate Evidence ID;
  
repeat while (More Evidence?) is (yes)
->no;

|Ranger|
:Write Detailed Description;

fork
  :What happened;
fork again
  :When (estimated time);
fork again
  :Who (suspects if known);
fork again
  :How (method used);
fork again
  :Why (suspected motive);
end fork

:Record Animals Involved;

if (Animals Injured/Dead?) then (yes)
  repeat
    :Document Each Animal;
    :Species, Age, Sex;
    :Injuries/Cause of Death;
    :Attach Photos;
  repeat while (More Animals?)
  
  |System|
  :Link Animal Records;
  :Update Animal Status;
else (no)
endif

:Record Suspects Information (if any);

if (Suspects Present/Caught?) then (yes)
  :Document Suspect Details;
  :Photograph Suspects;
  :Record Statements;
  :Confiscate Illegal Items;
  
  |System|
  :Create Suspect Records;
  :Link to Incident;
else (no)
  :Note Suspect Descriptions;
endif

|Ranger|
:Submit Incident Report;

|System|
:Validate Report Completeness;

if (All Required Fields Complete?) then (yes)
  :Save Incident Report;
  :Generate Report ID;
  :Notify Supervisor;
else (no)
  |Ranger|
  :Complete Missing Information;
  :Resubmit;
endif

|Supervisor|
:Review Incident Report;

if (Follow-up Needed?) then (yes)
  fork
    if (Investigation Required?) then (yes)
      :Assign Investigation Team;
      :Create Investigation Tasks;
    else (no)
    endif
  fork again
    if (Law Enforcement Needed?) then (yes)
      :Forward to Police;
      :Provide Evidence;
    else (no)
    endif
  fork again
    if (Veterinary Care Needed?) then (yes)
      :Coordinate Animal Treatment;
      :Track Recovery;
    else (no)
    endif
  end fork
else (no)
endif

|System|
:Update Incident Status;
:Add to Statistics;
:Update Hotspot Analysis;

if (Similar Pattern Detected?) then (yes)
  :Generate Pattern Alert;
  :Recommend Increased Patrols;
else (no)
endif

|Manager|
:Review Incident Trends;
:Adjust Patrol Strategy;

stop

@enduml
```

## 4. Report Generation Workflow Activity Diagram

```plantuml
@startuml
|User_Analyst_Manager|
start
:Access Reports Module;

:View Report Dashboard;

if (Report Type?) then (scheduled)
  
  |System|
  :Load Scheduled Reports;
  :Display Report List;
  
  |User_Analyst_Manager|
  :Select Report;
  :View Report Details;
  
  if (Action?) then (download)
    :Download Report;
    stop
  elseif (modify schedule)
    :Edit Schedule Settings;
    |System|
    :Update Schedule;
    stop
  else (view)
    :Open Report;
    stop
  endif
  
elseif (custom) then
  
  |User_Analyst_Manager|
  :Click "Create Custom Report";
  
  :Select Report Template;
  note right
    Templates:
    - Incident Summary
    - Patrol Activity
    - Animal Tracking
    - Alert Analysis
    - Performance Metrics
    - Executive Summary
  end note
  
  :Configure Report Parameters;
  fork
    :Select Start Date;
  fork again
    :Select End Date;
  end fork
  
  |System|
  :Validate Date Range;
  
  if (Valid?) then (yes)
  else (no)
    :Show Error Message;
    |User_Analyst_Manager|
    :Correct Date Range;
  endif
  
  |User_Analyst_Manager|
  :Apply Filters (Optional);
  
  fork
    if (Location Filter?) then (yes)
      :Select Regions/Zones;
    else (no)
    endif
  fork again
    if (Species Filter?) then (yes)
      :Select Species;
    else (no)
    endif
  fork again
    if (Incident Type Filter?) then (yes)
      :Select Incident Types;
    else (no)
    endif
  fork again
    if (Ranger Filter?) then (yes)
      :Select Rangers;
    else (no)
    endif
  end fork
  
  :Select Report Sections;
  
  repeat
    :Choose Section;
    note right
      Sections:
      - Executive Summary
      - Statistics
      - Charts & Graphs
      - Maps
      - Detailed Tables
      - Incident List
      - Evidence Photos
      - Recommendations
    end note
  repeat while (Add More Sections?)
  
  :Select Visualizations;
  
  repeat
    if (Chart Type?) then (trend)
      :Add Trend Chart;
    elseif (pie)
      :Add Pie Chart;
    elseif (bar)
      :Add Bar Chart;
    elseif (heatmap)
      :Add Risk Heatmap;
    else (table)
      :Add Data Table;
    endif
  repeat while (Add More Charts?)
  
  :Choose Export Format;
  note right
    Formats:
    - PDF (default)
    - Excel
    - CSV
    - JSON
  end note
  
  if (Save Configuration?) then (yes)
    :Enter Configuration Name;
    |System|
    :Save Report Template;
  else (no)
  endif
  
  |User_Analyst_Manager|
  :Click "Generate Report";
  
  |System|
  :Validate Configuration;
  :Create Report Job;
  :Queue for Processing;
  
  :Display "Report Generating...";
  
  |User_Analyst_Manager|
  :Continue Working or Wait;
  
  |Report_Service|
  :Fetch Data from Database;
  
  partition "Data Collection" {
    fork
      :Query Incidents;
    fork again
      :Query Alerts;
    fork again
      :Query Patrols;
    fork again
      :Query Animals;
    end fork
  }
  
  :Apply Filters to Data;
  :Calculate Statistics;
  
  partition "Analysis" {
    fork
      :Calculate Totals;
    fork again
      :Calculate Averages;
    fork again
      :Calculate Trends;
    fork again
      :Identify Patterns;
    end fork
  }
  
  :Generate Visualizations;
  
  partition "Chart Generation" {
    repeat
      :Create Chart;
      :Export as Image;
    repeat while (More Charts?)
  }
  
  :Generate Maps;
  
  if (Include Maps?) then (yes)
    fork
      :Create Incident Map;
    fork again
      :Create Heat Map;
    fork again
      :Create Patrol Coverage Map;
    end fork
  else (no)
  endif
  
  :Compile Report Document;
  
  partition "Document Assembly" {
    :Add Title Page;
    :Add Table of Contents;
    :Add Executive Summary;
    :Add Data Sections;
    :Add Charts & Maps;
    :Add Detailed Tables;
    :Add Appendices;
    :Add Footer (page numbers, date);
  }
  
  :Generate Output File;
  
  if (Format?) then (PDF)
    :Export to PDF;
  elseif (Excel)
    :Export to Excel;
  elseif (CSV)
    :Export to CSV;
  else (JSON)
    :Export to JSON;
  endif
  
  :Upload to Storage;
  :Update Report Status to COMPLETED;
  :Send Notification to User;
  
  |User_Analyst_Manager|
  :Receive Email Notification;
  :Click Notification or Check Dashboard;
  
  |System|
  :Display "Report Ready";
  :Provide Download Link;
  
  |User_Analyst_Manager|
  :Download Report;
  
  if (Share Report?) then (yes)
    :Enter Recipient Emails;
    |System|
    :Send Report via Email;
  else (no)
  endif
  
  if (Schedule Future Reports?) then (yes)
    :Configure Schedule;
    note right
      Frequency:
      - Daily
      - Weekly
      - Monthly
      - Quarterly
    end note
    |System|
    :Create Scheduled Report;
  else (no)
  endif
  
endif

stop

@enduml
```

## 5. Wildlife Tracking and Monitoring Activity Diagram

```plantuml
@startuml
|GPS Collar|
start

repeat
  :Wait (30 minutes);
  :Acquire GPS Signal;
  
  if (Signal Acquired?) then (yes)
    :Record Position Data;
    note right
      Data:
      - Latitude
      - Longitude
      - Altitude
      - Speed
      - Heading
      - Accuracy
      - Timestamp
      - Battery level
      - Temperature
    end note
    
    if (Connectivity Available?) then (yes)
      :Transmit Data via GPRS/Satellite;
      
      |Gateway_Server|
      :Receive GPS Packet;
      :Validate Data Format;
      
      if (Valid?) then (yes)
        :Parse Location Data;
        :Queue for Processing;
        
        |Location_Processor|
        :Retrieve from Queue;
        :Look up Animal Record;
        
        if (Animal Found?) then (yes)
          
          :Validate Coordinates;
          
          if (Coordinates Valid?) then (yes)
            :Store Location in Database;
            :Update Animal Last Seen;
            
            |Geofence_Checker|
            fork
              :Check Geofences;
              
              if (Boundary Violation?) then (yes)
                :Create Boundary Violation Record;
                :Generate Alert;
                
                |Alert_System|
                :Create Geofence Breach Alert;
                :Notify Rangers;
              else (no)
              endif
            fork again
              |Movement_Analyzer|
              :Analyze Movement Pattern;
              :Compare with Historical Data;
              
              if (Anomaly Detected?) then (yes)
                if (Anomaly Type?) then (unusual speed)
                  :Rapid Movement Detected;
                  :Possible Pursuit;
                  :Generate High Priority Alert;
                elseif (stationary)
                  :Animal Stationary > 12 hours;
                  :Possible Injury;
                  :Generate Medium Priority Alert;
                elseif (erratic)
                  :Erratic Movement Pattern;
                  :Possible Distress;
                  :Generate Alert;
                else (other)
                  :Log Anomaly;
                endif
                
                |Alert_System|
                :Create Movement Anomaly Alert;
                :Notify Wildlife Team;
              else (no)
                :Normal Movement;
              endif
            fork again
              |Distance_Calculator|
              :Calculate Distance from Last Position;
              :Update Daily Distance Traveled;
            end fork
            
            |WebSocket Server|
            :Broadcast Location Update;
            
            |Dashboard_Users|
            :Receive Real-time Update;
            :Update Animal Marker on Map;
            :Update Movement Trail;
            
          else (no - invalid coordinates)
            :Log Error;
            :Discard Data Point;
          endif
          
        else (no - animal not found)
          :Log Warning;
          :Create Unregistered Collar Alert;
        endif
        
      else (no - invalid format)
        :Log Error;
        :Discard Packet;
      endif
      
    else (no - no connectivity)
      |GPS Collar|
      :Store Locally;
      :Add to Upload Queue;
      note right
        Will retry when
        connectivity restored
      end note
    endif
    
  else (no - no GPS signal)
    |GPS Collar|
    :Log GPS Failure;
    :Increment Failed Attempts;
    
    if (Failed Attempts > 10?) then (yes)
      if (Next Connectivity Available?) then (yes)
        :Send Collar Malfunction Alert;
        
        |System|
        :Create Equipment Alert;
        :Notify Administrator;
      else (no)
        :Continue Retry;
      endif
    else (no)
      :Retry on Next Cycle;
    endif
  endif
  
  |GPS Collar|
  :Check Battery Level;
  
  if (Battery < 20%?) then (yes)
    if (Connectivity Available?) then (yes)
      :Send Low Battery Alert;
      
      |System|
      :Create Equipment Maintenance Alert;
      :Schedule Collar Replacement;
      :Notify Field Team;
    else (no)
      :Flag for Alert on Next Connection;
    endif
  else (no)
  endif
  
repeat while (Collar Active?)

stop

@enduml
```

## Activity Diagram Design Notes

### Symbols Used

- **Start/End**: Rounded rectangles (start, stop)
- **Activity**: Rectangles with rounded corners
- **Decision**: Diamonds (if/else conditions)
- **Fork/Join**: Thick bars (parallel activities)
- **Swimlanes**: Vertical partitions showing actor responsibilities
- **Notes**: Attached explanations

### Key Workflows Covered

1. **Alert Handling**: From detection to resolution
2. **Patrol Planning**: From planning to execution and reporting
3. **Incident Management**: Evidence collection and documentation
4. **Report Generation**: Custom and scheduled reports
5. **Wildlife Tracking**: GPS data collection and real-time analysis

### Process Characteristics

- **Parallel Processing**: Multiple activities occurring simultaneously
- **Decision Points**: Conditional branching based on circumstances
- **Error Handling**: Validation and error recovery paths
- **Real-time Updates**: WebSocket broadcasts to connected clients
- **Async Operations**: Background processing with queues

---

**End of Activity Diagrams**

