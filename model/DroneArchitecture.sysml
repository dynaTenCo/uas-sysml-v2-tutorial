// ============================================================
// SysML v2 Drone Architecture - System Assembly
// ============================================================

package DroneArchitecture {
    public import DroneLibrary::*;

    // Global instance of the Unmanned Aerial System (UAS)
    part uas : SurveillanceDroneSystem;

    // Functional layer: each function is allocated to the part that performs it
    action senseEnvironment : SenseEnvironment;
    action estimateState : EstimateState;
    action controlFlight : ControlFlight;
    action manageBattery : ManageBattery;
    action streamTelemetry : StreamTelemetry;

    allocate senseEnvironment to uas.drone.sensors;
    allocate estimateState to uas.drone.navigation;
    allocate controlFlight to uas.drone.controller;
    allocate manageBattery to uas.drone.battery;
    allocate streamTelemetry to uas.drone.telemetry;

    // Item flows: what data moves between parts, and along which ports
    flow sensorData of SensorData from uas.drone.sensors.dataOut to uas.drone.controller.sensorIn;
    flow navData of FlightTelemetry from uas.drone.navigation.navOut to uas.drone.controller.navIn;
    flow batteryData of BatteryStatus from uas.drone.battery.pwrOut to uas.drone.controller.batteryIn;
    flow motorCommands of ControlCommand from uas.drone.controller.motorOut to uas.drone.motors.cmdIn;
    flow telemetryDownlink of FlightTelemetry from uas.drone.controller.telemetryOut to uas.drone.telemetry.comms;
    flow radioDownlink of FlightTelemetry from uas.drone.telemetry.comms to uas.controller.comms;
}
