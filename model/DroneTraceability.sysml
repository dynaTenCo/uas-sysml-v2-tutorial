// ============================================================
// SysML v2 Drone Traceability - Digital Thread Connections
// ============================================================

package DroneTraceability {
    public import DroneRequirements::*;
    public import DroneArchitecture::*;

    // Satisfaction Relationships linking Design to Requirements
    satisfy flightEndurance    by uas.drone;
    satisfy batteryCapacity    by uas.drone.battery;
    satisfy batteryLowWarning  by uas.drone.battery;
    satisfy motorThrust        by uas.drone.motors;
    satisfy proximityDetection by uas.drone.sensors;
    satisfy ingresProtection   by uas.drone.airframe;
    satisfy navigationSystem   by uas.drone.navigation;
    satisfy telemetryTransmission by uas.drone.telemetry;
    satisfy maxWeight          by uas.drone;
    satisfy powerBudget        by uas.drone;

    // Controller and Link specific
    satisfy controllerUserInterface by uas.controller;
    satisfy controllerEndurance     by uas.controller;
    satisfy controlLinkRange        by uas;

    // Requirements with no derivation: satisfied directly by the design element that owns the value
    satisfy maxSpeed           by uas.drone;
    satisfy operatingAltitude  by uas.drone;
    satisfy weatherTolerance   by uas.drone;
    satisfy obstacleAvoidance  by uas.drone;
    satisfy failSafeLanding    by uas.drone;
    satisfy airframeStructuralLoad by uas.drone.airframe;
    satisfy linkLossResponse   by uas.drone;
}
