// ============================================================
// SysML v2 Drone Verification - Test Plan
// ============================================================

package DroneVerification {
    public import DroneLibrary::*;
    public import DroneRequirements::*;
    public import DroneArchitecture::*;

    // Verification Usages with Objectives
    verification flightEnduranceTest : FlightEnduranceTest {
        subject :>> drone = uas.drone;
        objective { verify flightEndurance; }
    }
    verification maxSpeedTest : MaxSpeedTest {
        subject :>> drone = uas.drone;
        objective { verify maxSpeed; }
    }
    verification altitudeEnvelopeTest : AltitudeEnvelopeTest {
        subject :>> drone = uas.drone;
        objective { verify operatingAltitude; }
    }
    verification failSafeLandingTest : FailSafeLandingTest {
        subject :>> drone = uas.drone;
        objective { verify failSafeLanding; }
    }
    verification obstacleAvoidanceTest : ObstacleAvoidanceTest {
        subject :>> drone = uas.drone;
        objective { verify obstacleAvoidance; }
    }
    verification weatherResilienceTest : WeatherResilienceTest {
        subject :>> drone = uas.drone;
        objective { 
            verify weatherTolerance;
        }
    }

    verification weightTest : WeightMeasurementTest {
        subject :>> drone = uas.drone;
        objective { verify maxWeight; }
    }

    verification powerTest : PowerConsumptionTest {
        subject :>> drone = uas.drone;
        objective { verify powerBudget; }
    }

    verification telemetryTest : TelemetryLinkTest {
        subject :>> drone = uas.drone;
        objective { verify telemetryTransmission; }
    }

    verification linkLossTest : LinkLossTest {
        subject :>> drone = uas.drone;
        objective { verify linkLossResponse; }
    }

    verification linkRangeTest : LinkRangeTest {
        subject :>> link = uas;
        objective { verify controlLinkRange; }
    }

    verification controllerEnduranceTest : ControllerEnduranceTest {
        subject :>> controller = uas.controller;
        objective { verify controllerEndurance; }
    }

    // Requirements added or closed in step 3: every SYS-/CON-/SR- requirement has a verify usage.
    verification batteryCapacityTest : BatteryCapacityTest {
        subject :>> battery = uas.drone.battery;
        objective { verify batteryCapacity; }
    }

    verification batteryThresholdTest : BatteryThresholdTest {
        subject :>> battery = uas.drone.battery;
        objective { verify batteryLowWarning; }
    }

    verification motorThrustTest : MotorThrustTest {
        subject :>> motors = uas.drone.motors;
        objective { verify motorThrust; }
    }

    verification proximitySensorTest : ProximitySensorTest {
        subject :>> sensors = uas.drone.sensors;
        objective { verify proximityDetection; }
    }

    verification navigationAccuracyTest : NavigationAccuracyTest {
        subject :>> navigation = uas.drone.navigation;
        objective {
            verify navigationSystem.gpsAccuracy;
            verify navigationSystem.altimeterAccuracy;
            verify navigationSystem.compassCalibration;
        }
    }

    verification controllerInterfaceInspection : ControllerInterfaceInspection {
        subject :>> controller = uas.controller;
        objective { verify controllerUserInterface; }
    }

    verification ingressProtectionInspection : IngressProtectionInspection {
        subject :>> airframe = uas.drone.airframe;
        objective { verify ingresProtection; }
    }

    verification structuralLoadTest : StructuralIntegrityTest {
        subject :>> airframe = uas.drone.airframe;
        objective { verify airframeStructuralLoad; }
    }
}
