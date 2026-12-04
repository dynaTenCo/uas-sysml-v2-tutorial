// ============================================================
// SysML v2 Drone Requirements - Needs and Technical Specs
// ============================================================

package DroneRequirements {
    private import RequirementDerivation::*;
    private import ScalarValues::*;
    public import DroneLibrary::*;

    // --- Stakeholder Requirements ---
    // Constraints bind to design attributes of the subject, so each one can pass or fail.
    // Rationale notes give the basis for each limit.
    requirement <'SR-001'> flightEndurance : PerformanceRequirement {
        doc /* The drone shall remain airborne for a minimum of 30 minutes. */
        subject drone : Drone;
        require constraint { drone.flightTime_min >= 30 }
    }

    requirement <'SR-002'> maxSpeed : PerformanceRequirement {
        doc /* The drone shall achieve a maximum horizontal speed of at least 15 m/s. */
        subject drone : Drone;
        require constraint { drone.maxHorizontalSpeed_mps >= 15 }
    }

    requirement <'SR-003'> operatingAltitude : PerformanceRequirement {
        doc /* The drone shall operate at altitudes between 0 and 400 feet AGL.
               Rationale: 400 ft AGL is the commonly applied small-UAS ceiling (e.g., FAA Part 107). */
        subject drone : Drone;
        require constraint { drone.minOperatingAltitude_ft >= 0 }
        require constraint { drone.maxOperatingAltitude_ft <= 400 }
    }

    requirement <'SR-004'> failSafeLanding : SafetyRequirement {
        doc /* The drone shall autonomously land safely when battery drops below 10%. */
        subject drone : Drone;
        require constraint { drone.battery.landingThreshold_pct <= 10 }
    }

    requirement <'SR-005'> obstacleAvoidance : SafetyRequirement {
        doc /* The drone shall detect and avoid obstacles within 5 meters. */
        subject drone : Drone;
        require constraint { drone.sensors.maxDetectionRange_m >= 5 }
    }

    requirement <'SR-006'> weatherTolerance : EnvironmentalRequirement {
        doc /* The drone shall operate in wind speeds up to 10 m/s. */
        subject drone : Drone;
        require constraint { drone.windTolerance_mps >= 10 }
    }

    // --- System Constraints ---
    requirement <'CON-001'> maxWeight : PerformanceRequirement {
        doc /* The drone weight shall be less than 1.5 kg. */
        subject drone : Drone;
        require constraint { drone.totalWeight_kg < 1.5 }
    }

    requirement <'CON-002'> powerBudget : PerformanceRequirement {
        doc /* The drone power budget shall be limited to 20 W average. */
        subject drone : Drone;
        require constraint { drone.totalPowerDraw_W <= 20 }
    }

    requirement <'CON-003'> controlLinkRange : PerformanceRequirement {
        doc /* The system shall maintain a reliable control link up to 2 km. */
        subject uas : SurveillanceDroneSystem;
        require constraint { uas.maxLinkRange_km >= 2 }
    }

    // --- System Requirements ---
    requirement <'SYS-001'> batteryCapacity : PerformanceRequirement {
        doc /* The battery shall provide a minimum capacity of 5000 mAh. */
        subject battery : BatterySystem;
        require constraint { battery.capacity_mAh >= 5000 }
    }

    requirement <'SYS-008'> controllerUserInterface : PerformanceRequirement {
        doc /* The controller shall provide dual-joystick input and a status display. */
        subject controller : HandheldController;
        require constraint { controller.joystickCount == 2 }
        require constraint { controller.displayPresent == true }
    }

    requirement <'SR-007'> controllerEndurance : PerformanceRequirement {
        doc /* The handheld controller shall operate for at least 4 hours. */
        subject controller : HandheldController;
        require constraint { controller.operatingTime_hr >= 4 }
    }

    requirement <'SYS-002'> batteryLowWarning : SafetyRequirement {
        doc /* Low-battery warning at 20%, RTH at 15%. */
        subject battery : BatterySystem;
        require constraint { battery.warningThreshold_pct == 20 }
        require constraint { battery.returnHomeThreshold_pct == 15 }
    }

    requirement <'SYS-003'> motorThrust : PerformanceRequirement {
        doc /* Each motor shall produce a minimum thrust of 800g. */
        subject motors : PropulsionSystem;
        require constraint { motors.thrustPerMotor_g >= 800 }
    }

    requirement <'SYS-004'> proximityDetection : SafetyRequirement {
        doc /* Obstacle detection up to 7 meters with 120-deg FOV. */
        subject sensors : SensorSuite;
        require constraint { sensors.maxDetectionRange_m >= 7 }
        require constraint { sensors.fieldOfView_deg >= 120 }
    }

    requirement <'SYS-005'> ingresProtection : EnvironmentalRequirement {
        doc /* The drone enclosure shall meet IP43 ingress protection rating. */
        subject airframe : Airframe;
        require constraint { airframe.ingressRating == "IP43" }
    }

    requirement <'SYS-006'> navigationSystem : PerformanceRequirement {
        doc /* The drone shall include a reliable navigation system. */
        subject navigation : NavigationModule;

        requirement <'SYS-006-a'> gpsAccuracy : PerformanceRequirement {
            subject navigation : NavigationModule;
            require constraint { navigation.positionAccuracy_m <= 1.5 }
        }
        requirement <'SYS-006-b'> altimeterAccuracy : PerformanceRequirement {
            subject navigation : NavigationModule;
            require constraint { navigation.altitudeAccuracy_m <= 0.5 }
        }
        requirement <'SYS-006-c'> compassCalibration : PerformanceRequirement {
            subject navigation : NavigationModule;
            require constraint { navigation.headingAccuracy_deg <= 2 }
        }
    }

    requirement <'SYS-007'> telemetryTransmission : PerformanceRequirement {
        doc /* The drone shall transmit telemetry to the ground station continuously at 1 Hz or faster.
               Basis: 1 Hz is the minimum for operator situational awareness; the design runs at 10 Hz. */
        subject telemetry : TelemetryModule;
        require constraint { telemetry.telemetryRate_Hz >= 1 }
    }

    requirement <'SYS-009'> airframeStructuralLoad : PerformanceRequirement {
        doc /* The airframe and motor mounts shall withstand a static load of 1.5 times MTOW
               without permanent deformation. Basis: 1.5x is the common structural safety factor for
               small UAS airframes. */
        subject airframe : Airframe;
        require constraint { airframe.structuralLoadFactor >= 1.5 }
    }

    requirement <'SYS-010'> linkLossResponse : SafetyRequirement {
        doc /* If the control link to the handheld controller is lost for more than 5 s,
               the drone shall begin an autonomous return-home. */
        subject drone : Drone;
        require constraint { drone.controller.linkLossTimeout_s <= 5 }
    }

    // --- Derivation Relationships ---
    // Only physically valid derivations remain. Speed, altitude, and weather are satisfied
    // directly by design elements in DroneTraceability.sysml.
    #derivation connection { end #original ::> flightEndurance; end #derive ::> batteryCapacity; }
    #derivation connection { end #original ::> failSafeLanding; end #derive ::> batteryLowWarning; }
    #derivation connection { end #original ::> obstacleAvoidance; end #derive ::> proximityDetection; }
}
