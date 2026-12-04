// ============================================================
// SysML v2 Drone Library - Reusable Definitions
// ============================================================

package DroneLibrary {
    public import ScalarValues::*;

    // --- Requirement Definitions ---
    requirement def PerformanceRequirement {
        doc /* A requirement related to system performance. */
    }

    requirement def SafetyRequirement {
        doc /* A requirement related to safe system operation. */
    }

    requirement def EnvironmentalRequirement {
        doc /* A requirement related to operating environment conditions. */
    }

    // --- Data Definitions (Items) ---
    item def FlightTelemetry;
    item def ControlCommand;
    item def SensorData;
    item def BatteryStatus;

    // --- Port Definitions (Logical) ---
    port def NavOutputPort {
        out telemetry : FlightTelemetry;
    }
    port def SensorOutputPort {
        out data : SensorData;
    }
    port def BatteryOutputPort {
        out status : BatteryStatus;
    }
    port def CommandInputPort {
        in command : ControlCommand;
    }
    port def TelemetryPort {
        inout data : FlightTelemetry;
    }

    // --- Calculations ---
    calc def EnduranceCalculation {
        in batteryEnergy_Wh : Real;
        in averagePowerDraw_W : Real;
        return estimatedEndurance_hr : Real = batteryEnergy_Wh / averagePowerDraw_W;
    }

    // --- Part Definitions ---
    // Input ports are conjugated (~) so that each connection joins an output end to an input end.
    part def FlightController {
        attribute weight_kg : Real = 0.05;
        port navIn : ~NavOutputPort;
        port sensorIn : ~SensorOutputPort;
        port batteryIn : ~BatteryOutputPort;
        port motorOut : ~CommandInputPort;
        port telemetryOut : TelemetryPort;
        attribute linkLossTimeout_s : Real = 5;
    }

    part def BatterySystem {
        doc /* Lithium-polymer battery pack with battery management system. */
        port pwrOut : BatteryOutputPort;
        attribute weight_kg : Real = 0.12;
        attribute capacity_mAh : Real = 5000;
        attribute nominalVoltage_V : Real = 3.7;
        attribute energy_Wh : Real = capacity_mAh * nominalVoltage_V / 1000;
        attribute warningThreshold_pct : Real = 20;
        attribute returnHomeThreshold_pct : Real = 15;
        attribute landingThreshold_pct : Real = 10;
    }

    part def PropulsionSystem {
        doc /* Four brushless DC motors with electronic speed controllers. */
        port cmdIn : CommandInputPort;
        attribute weight_kg : Real = 0.30;
        attribute thrustPerMotor_g : Real = 850;
    }

    part def SensorSuite {
        doc /* Multi-directional ultrasonic and optical flow sensors. */
        port dataOut : SensorOutputPort;
        attribute weight_kg : Real = 0.08;
        attribute maxDetectionRange_m : Real = 7;
        attribute fieldOfView_deg : Real = 120;
    }

    part def Airframe {
        doc /* Carbon fibre frame with sealed electronics bay. */
        attribute weight_kg : Real = 0.40;
        attribute ingressRating : String = "IP43";
        attribute structuralLoadFactor : Real = 1.5;
    }

    part def NavigationModule {
        doc /* Integrated GPS/GNSS, barometer, and magnetometer unit. */
        port navOut : NavOutputPort;
        attribute weight_kg : Real = 0.05;
        attribute positionAccuracy_m : Real = 1.2;
        attribute altitudeAccuracy_m : Real = 0.4;
        attribute headingAccuracy_deg : Real = 1.5;
    }

    part def TelemetryModule {
        doc /* Telemetry radio for ground station communication. */
        port comms : TelemetryPort;
        attribute weight_kg : Real = 0.03;
        attribute telemetryRate_Hz : Real = 10;
    }

    part def Drone {
        doc /* Complete surveillance drone assembly. */
        part battery    : BatterySystem;
        part motors     : PropulsionSystem;
        part sensors    : SensorSuite;
        part airframe   : Airframe;
        part navigation : NavigationModule;
        part telemetry  : TelemetryModule;
        part controller : FlightController;

        // Internal Data Flow Connections
        connect navigation.navOut to controller.navIn;
        connect sensors.dataOut to controller.sensorIn;
        connect battery.pwrOut to controller.batteryIn;
        connect controller.motorOut to motors.cmdIn;
        connect controller.telemetryOut to telemetry.comms;

        // System-level roll-ups and design values
        attribute totalWeight_kg : Real = battery.weight_kg + motors.weight_kg + sensors.weight_kg
            + airframe.weight_kg + navigation.weight_kg + telemetry.weight_kg + controller.weight_kg;
        attribute totalPowerDraw_W : Real = 18;
        attribute maxHorizontalSpeed_mps : Real = 17;
        attribute maxOperatingAltitude_ft : Real = 400;
        attribute minOperatingAltitude_ft : Real = 0;
        attribute windTolerance_mps : Real = 12;

        // Flight time is derived from the battery energy and the power budget
        attribute flightTime_min : Real = 60 * EnduranceCalculation(battery.energy_Wh, totalPowerDraw_W);

        // Operational state machine
        state flightMode : FlightMode;
    }

    part def JoystickUnit;
    part def DisplayUnit;

    part def HandheldController {
        doc /* Handheld unit for manual pilot control and telemetry monitoring. */
        part joysticks : JoystickUnit;
        part display : DisplayUnit;
        port comms : TelemetryPort;
        attribute operatingTime_hr : Real = 5;
        attribute joystickCount : Integer = 2;
        attribute displayPresent : Boolean = true;
    }

    part def SurveillanceDroneSystem {
        doc /* Top-level Unmanned Aerial System (UAS). */
        part drone : Drone;
        part controller : HandheldController;
        attribute maxLinkRange_km : Real = 2.5;

        // Long-range radio link (Digital Thread)
        connect controller.comms to drone.telemetry.comms;
    }

    // --- Signal Definitions (triggers are modeled as items, not attributes) ---
    item def TakeoffCommand;
    item def LandCommand;
    item def NavigateCommand;
    item def HoldCommand;
    item def ReturnHomeCommand;
    item def AltReachedSignal;
    item def TouchdownSignal;
    item def EmergencySignal;
    item def ObstacleAvoidanceSignal;
    // Warning at 20%: notification only, no change of flight mode
    item def BatteryLowWarning;
    // Reached at 10%: forces landing
    item def BatteryCriticalSignal;
    item def LinkLostSignal;
    
    item def TakeoffFailure {
        attribute failureReason : String;
        attribute errorCode : Integer;
        doc /* Triggered when the system detects a failure during the takeoff sequence. */
    }

    // --- State Machine Definitions ---
    state def FlightMode {
        doc /* Defines the operational modes of the drone. */

        entry; then Ground;

        state Ground {
            state Idle;
        }
        state TakingOff {
            state SpoolingMotors;
            then Lifting;
            state Lifting;
        }
        state Hovering {
            state Stabilizing;
        }
        state Moving {
            state Navigating;
        }
        state ReturningHome;
        state Landing {
            state Descending;
            then Disarming;
            state Disarming;
        }
        state EmergencyFailsafe {
            state EmergencyRTH;
            then ForcedLanding;
            state ForcedLanding;
        }

        // --- Nominal transitions ---
        transition first Ground accept TakeoffCommand then TakingOff;
        transition first TakingOff accept AltReachedSignal then Hovering;
        transition first Hovering accept NavigateCommand then Moving;
        transition first Moving accept HoldCommand then Hovering;
        transition first Hovering accept LandCommand then Landing;
        transition first Landing accept TouchdownSignal then Ground;

        // --- Battery-driven transitions (15% return home, 10% forced landing) ---
        transition first Hovering accept ReturnHomeCommand then ReturningHome;
        transition first Moving accept ReturnHomeCommand then ReturningHome;
        transition first ReturningHome accept LandCommand then Landing;
        transition first Hovering accept BatteryCriticalSignal then Landing;
        transition first Moving accept BatteryCriticalSignal then Landing;
        transition first ReturningHome accept BatteryCriticalSignal then Landing;

        // --- Control link loss (return home after linkLossTimeout_s) ---
        transition first Hovering accept LinkLostSignal then ReturningHome;
        transition first Moving accept LinkLostSignal then ReturningHome;

        // --- Failure & Emergency transitions ---
        transition first TakingOff accept TakeoffFailure then EmergencyFailsafe;
        transition first TakingOff accept EmergencySignal then EmergencyFailsafe;
        transition first Hovering accept EmergencySignal then EmergencyFailsafe;
        transition first Moving accept EmergencySignal then EmergencyFailsafe;
        transition first Moving accept ObstacleAvoidanceSignal then Hovering;
        transition first EmergencyFailsafe then Landing;
    }


    // --- Functional Layer (what the system does; allocated to physical parts in DroneArchitecture) ---
    action def SenseEnvironment {
        doc /* Acquire range and obstacle data around the drone. */
    }
    action def EstimateState {
        doc /* Fuse GPS, altimeter, and compass into position and attitude. */
    }
    action def ControlFlight {
        doc /* Convert navigation state and commands into motor outputs. */
    }
    action def ManageBattery {
        doc /* Monitor state of charge and raise threshold signals at 20%, 15%, and 10%. */
    }
    action def StreamTelemetry {
        doc /* Send flight telemetry to the handheld controller at the telemetry rate. */
    }

    // --- Verification Definitions ---
    verification def FlightEnduranceTest {
        doc /* Full-charge hover test measuring time-to-land. */
        subject drone : Drone;
    }

    verification def MaxSpeedTest {
        doc /* Straight-line GPS-timed speed run at full throttle. */
        subject drone : Drone;
    }

    verification def AltitudeEnvelopeTest {
        doc /* Controlled ascent to maximum altitude. */
        subject drone : Drone;
    }

    verification def FailSafeLandingTest {
        doc /* Battery-depletion simulation verifying autonomous landing. */
        subject drone : Drone;
    }

    verification def StructuralIntegrityTest {
        doc /* Static load test of airframe and motor mounts at 1.5x MTOW (SYS-009). */
        subject airframe : Airframe;
    }

    verification def BatteryCapacityTest {
        doc /* Rated capacity measured by full discharge at nominal load. */
        subject battery : BatterySystem;
    }

    verification def BatteryThresholdTest {
        doc /* Discharge simulation confirming warning at 20%, RTH at 15%, and forced landing at 10%. */
        subject battery : BatterySystem;
    }

    verification def MotorThrustTest {
        doc /* Static thrust stand measurement per motor/propeller combination. */
        subject motors : PropulsionSystem;
    }

    verification def ProximitySensorTest {
        doc /* Range and field-of-view measurement against calibrated targets. */
        subject sensors : SensorSuite;
    }

    verification def NavigationAccuracyTest {
        doc /* Position, altitude, and heading accuracy against a surveyed reference. */
        subject navigation : NavigationModule;
    }

    verification def ControllerInterfaceInspection {
        doc /* Inspection of joystick count and status display on the handheld controller. */
        subject controller : HandheldController;
    }

    verification def IngressProtectionInspection {
        doc /* Inspection and IEC 60529 IP43 test of the enclosure. */
        subject airframe : Airframe;
    }

    verification def ObstacleAvoidanceTest {
        doc /* Sensor-driven collision avoidance logic test. */
        subject drone : Drone;
    }

    verification def WeatherResilienceTest {
        doc /* Operational test under simulated wind and light rain. */
        subject drone : Drone;
    }

    verification def WeightMeasurementTest {
        doc /* Physical weighing of the fully assembled drone. */
        subject drone : Drone;
    }

    verification def PowerConsumptionTest {
        doc /* Measurement of average power draw during various flight phases. */
        subject drone : Drone;
    }

    verification def TelemetryLinkTest {
        doc /* Validation of telemetry data link range and reliability. */
        subject drone : Drone;
    }

    verification def LinkRangeTest {
        doc /* Field test to verify the 2km communication range between drone and controller. */
        subject link : SurveillanceDroneSystem;
    }

    verification def LinkLossTest {
        doc /* Field test: cut the control link and confirm return-home starts after the timeout. */
        subject drone : Drone;
    }

    verification def ControllerEnduranceTest {
        doc /* Continuous operation test of the handheld controller. */
        subject controller : HandheldController;
    }
}
