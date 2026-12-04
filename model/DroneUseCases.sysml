package DroneUseCases {
    public import DroneLibrary::*;
    public import DroneArchitecture::*;

    // Actors are external to the system boundary
    part def Operator {
        doc /* Person who plans and flies the mission with the handheld controller. */
    }

    // Mission-level use case: the operator's goal
    use case def PerformSurveillanceMission {
        subject system : SurveillanceDroneSystem;
        actor operator : Operator;
        objective {
            doc /* Collect surveillance data over an assigned area and return safely. */
        }
    }

    use case performSurveillanceMission : PerformSurveillanceMission {
        subject :>> system = uas;
        actor :>> operator : Operator;
    }
}
