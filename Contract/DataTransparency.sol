// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DataTransparency {

    // Estructura de registro de viajes
    struct Trip {
        uint256 tripId;
        uint256 vehicleId;
        address passenger;
        uint256 startTime;
        uint256 endTime;
        string origin;
        string destination;
        uint256 numPassengers;
        bool completed;
    }

    // Estructura de registro de mantenimiento de vehículos
    struct MaintenanceRecord {
        uint256 maintenanceId;
        uint256 vehicleId;
        uint256 maintenanceDate;
        string maintenanceType;
        string description;
        bool completed;
        uint256 cost;
    }

    // Estructura de proyecto de investigación
    struct ResearchProject {
        uint256 projectId;
        string projectName;
        uint256 startDate;
        uint256 endDate;
        string results;
        uint256 allocatedFunds;
        uint256 fundsSpent;
        bool completed;
    }

    // Mapeo de registros de viajes
    mapping(uint256 => Trip) public trips;
    // Mapeo de registros de mantenimiento
    mapping(uint256 => MaintenanceRecord) public maintenanceRecords;
    // Mapeo de proyectos de investigación
    mapping(uint256 => ResearchProject) public researchProjects;

    // Contadores
    uint256 public tripIdCounter;
    uint256 public maintenanceIdCounter;
    uint256 public projectIdCounter;

    // Eventos
    event TripRecorded(uint256 indexed tripId, address indexed passenger, uint256 vehicleId, uint256 startTime, uint256 endTime, string origin, string destination, uint256 numPassengers);
    event MaintenanceRecorded(uint256 indexed maintenanceId, uint256 vehicleId, uint256 maintenanceDate, string maintenanceType, string description, uint256 cost);
    event ResearchProjectRecorded(uint256 indexed projectId, string projectName, uint256 startDate, uint256 endDate, string results, uint256 allocatedFunds);

    // Modificadores
    modifier tripExists(uint256 _tripId) {
        require(trips[_tripId].tripId != 0, "Trip does not exist.");
        _;
    }

    modifier maintenanceExists(uint256 _maintenanceId) {
        require(maintenanceRecords[_maintenanceId].maintenanceId != 0, "Maintenance record does not exist.");
        _;
    }

    modifier researchExists(uint256 _projectId) {
        require(researchProjects[_projectId].projectId != 0, "Research project does not exist.");
        _;
    }

    // Constructor
    constructor() {
        tripIdCounter = 1;
        maintenanceIdCounter = 1;
        projectIdCounter = 1;
    }

    // Función para registrar un viaje
    function recordTrip(uint256 _vehicleId, address _passenger, uint256 _startTime, uint256 _endTime, string memory _origin, string memory _destination, uint256 _numPassengers) public {
        uint256 newTripId = tripIdCounter++;

        trips[newTripId] = Trip({
            tripId: newTripId,
            vehicleId: _vehicleId,
            passenger: _passenger,
            startTime: _startTime,
            endTime: _endTime,
            origin: _origin,
            destination: _destination,
            numPassengers: _numPassengers,
            completed: true
        });

        // Emitir evento de viaje registrado
        emit TripRecorded(newTripId, _passenger, _vehicleId, _startTime, _endTime, _origin, _destination, _numPassengers);
    }

    // Función para registrar un mantenimiento de vehículo
    function recordMaintenance(uint256 _vehicleId, uint256 _maintenanceDate, string memory _maintenanceType, string memory _description, uint256 _cost) public {
        uint256 newMaintenanceId = maintenanceIdCounter++;

        maintenanceRecords[newMaintenanceId] = MaintenanceRecord({
            maintenanceId: newMaintenanceId,
            vehicleId: _vehicleId,
            maintenanceDate: _maintenanceDate,
            maintenanceType: _maintenanceType,
            description: _description,
            completed: true,
            cost: _cost
        });

        // Emitir evento de mantenimiento registrado
        emit MaintenanceRecorded(newMaintenanceId, _vehicleId, _maintenanceDate, _maintenanceType, _description, _cost);
    }

    // Función para registrar un proyecto de investigación
    function recordResearchProject(string memory _projectName, uint256 _startDate, uint256 _endDate, string memory _results, uint256 _allocatedFunds) public {
        uint256 newProjectId = projectIdCounter++;

        researchProjects[newProjectId] = ResearchProject({
            projectId: newProjectId,
            projectName: _projectName,
            startDate: _startDate,
            endDate: _endDate,
            results: _results,
            allocatedFunds: _allocatedFunds,
            fundsSpent: 0,
            completed: true
        });

        // Emitir evento de proyecto de investigación registrado
        emit ResearchProjectRecorded(newProjectId, _projectName, _startDate, _endDate, _results, _allocatedFunds);
    }

    // Función para obtener los detalles de un viaje
    function getTripDetails(uint256 _tripId) public view tripExists(_tripId) returns (Trip memory) {
        return trips[_tripId];
    }

    // Función para obtener los detalles de un mantenimiento de vehículo
    function getMaintenanceDetails(uint256 _maintenanceId) public view maintenanceExists(_maintenanceId) returns (MaintenanceRecord memory) {
        return maintenanceRecords[_maintenanceId];
    }

    // Función para obtener los detalles de un proyecto de investigación
    function getResearchProjectDetails(uint256 _projectId) public view researchExists(_projectId) returns (ResearchProject memory) {
        return researchProjects[_projectId];
    }

    // Función para obtener el ID del próximo viaje
    function getNextTripId() public view returns (uint256) {
        return tripIdCounter;
    }

    // Función para obtener el ID del próximo mantenimiento
    function getNextMaintenanceId() public view returns (uint256) {
        return maintenanceIdCounter;
    }

    // Función para obtener el ID del próximo proyecto de investigación
    function getNextResearchProjectId() public view returns (uint256) {
        return projectIdCounter;
    }

    // Función para verificar la integridad de los datos de un viaje mediante un hash
    function getTripDataHash(uint256 _tripId) public view tripExists(_tripId) returns (bytes32) {
        Trip memory trip = trips[_tripId];
        return keccak256(abi.encodePacked(
            trip.tripId,
            trip.vehicleId,
            trip.passenger,
            trip.startTime,
            trip.endTime,
            trip.origin,
            trip.destination,
            trip.numPassengers,
            trip.completed
        ));
    }

    // Función para verificar la integridad de los datos de un mantenimiento mediante un hash
    function getMaintenanceDataHash(uint256 _maintenanceId) public view maintenanceExists(_maintenanceId) returns (bytes32) {
        MaintenanceRecord memory record = maintenanceRecords[_maintenanceId];
        return keccak256(abi.encodePacked(
            record.maintenanceId,
            record.vehicleId,
            record.maintenanceDate,
            record.maintenanceType,
            record.description,
            record.completed,
            record.cost
        ));
    }

    // Función para verificar la integridad de los datos de un proyecto de investigación mediante un hash
    function getResearchDataHash(uint256 _projectId) public view researchExists(_projectId) returns (bytes32) {
        ResearchProject memory project = researchProjects[_projectId];
        return keccak256(abi.encodePacked(
            project.projectId,
            project.projectName,
            project.startDate,
            project.endDate,
            project.results,
            project.allocatedFunds,
            project.fundsSpent,
            project.completed
        ));
    }
}
