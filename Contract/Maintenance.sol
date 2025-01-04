// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Maintenance {

    // Estructura de mantenimiento
    struct MaintenanceRecord {
        uint256 maintenanceId;
        uint256 vehicleId;
        address owner;
        uint256 maintenanceDate;
        string maintenanceType; // "Preventive", "Corrective"
        string maintenanceDescription;
        uint256 cost;
        bool completed;  // Si el mantenimiento fue completado
    }

    // Estructura de vehículo
    struct Vehicle {
        uint256 capacity;
        uint256 vehicleType;  // 1 = Passenger, 2 = Cargo
        uint256 minPassengers;
        uint256 minPackages;
        uint256 minCargoVolume;
        bool isUnderMaintenance;  // Indica si el vehículo está en mantenimiento
    }

    // Mapeo de ID de mantenimiento
    mapping(uint256 => MaintenanceRecord) public maintenanceRecords;

    // Mapeo de vehículos registrados
    mapping(uint256 => Vehicle) public vehicles;

    // Contadores de mantenimiento y vehículos
    uint256 public maintenanceIdCounter;
    uint256 public vehicleIdCounter;

    // Eventos
    event MaintenanceScheduled(uint256 indexed maintenanceId, uint256 indexed vehicleId, address indexed owner, uint256 maintenanceDate, string maintenanceType, string maintenanceDescription, uint256 cost);
    event MaintenanceCompleted(uint256 indexed maintenanceId, uint256 indexed vehicleId, bool completed);

    // Modificadores
    modifier vehicleExists(uint256 _vehicleId) {
        require(vehicles[_vehicleId].capacity > 0, "Vehicle does not exist.");
        _;
    }

    modifier notUnderMaintenance(uint256 _vehicleId) {
        require(!vehicles[_vehicleId].isUnderMaintenance, "Vehicle is currently under maintenance.");
        _;
    }

    // Constructor
    constructor() {
        maintenanceIdCounter = 1;  // Inicia con el primer ID de mantenimiento
        vehicleIdCounter = 1;      // Inicia con el primer ID de vehículo
    }

    // Función para registrar un vehículo
    function registerVehicle(uint256 _capacity, uint256 _vehicleType, uint256 _minPassengers, uint256 _minPackages, uint256 _minCargoVolume) public {
        vehicles[vehicleIdCounter++] = Vehicle({
            capacity: _capacity,
            vehicleType: _vehicleType,
            minPassengers: _minPassengers,
            minPackages: _minPackages,
            minCargoVolume: _minCargoVolume,
            isUnderMaintenance: false
        });
    }

    // Función para programar mantenimiento de un vehículo
    function scheduleMaintenance(uint256 _vehicleId, string memory _maintenanceType, string memory _maintenanceDescription, uint256 _cost) 
        public 
        vehicleExists(_vehicleId) 
        notUnderMaintenance(_vehicleId)
    {
        uint256 newMaintenanceId = maintenanceIdCounter++;

        // Marcar el vehículo como en mantenimiento
        vehicles[_vehicleId].isUnderMaintenance = true;

        // Registrar el mantenimiento
        maintenanceRecords[newMaintenanceId] = MaintenanceRecord({
            maintenanceId: newMaintenanceId,
            vehicleId: _vehicleId,
            owner: msg.sender,
            maintenanceDate: block.timestamp,
            maintenanceType: _maintenanceType,
            maintenanceDescription: _maintenanceDescription,
            cost: _cost,
            completed: false
        });

        // Emitir el evento de programación de mantenimiento
        emit MaintenanceScheduled(newMaintenanceId, _vehicleId, msg.sender, block.timestamp, _maintenanceType, _maintenanceDescription, _cost);
    }

    // Función para marcar el mantenimiento como completado
    function completeMaintenance(uint256 _maintenanceId) public {
        MaintenanceRecord storage record = maintenanceRecords[_maintenanceId];

        require(record.maintenanceId != 0, "Maintenance record does not exist.");
        require(msg.sender == record.owner, "Only the owner can complete the maintenance.");
        require(!record.completed, "Maintenance is already completed.");

        // Marcar mantenimiento como completado
        record.completed = true;

        // Desmarcar el vehículo como en mantenimiento
        vehicles[record.vehicleId].isUnderMaintenance = false;

        // Emitir el evento de finalización de mantenimiento
        emit MaintenanceCompleted(_maintenanceId, record.vehicleId, true);
    }

    // Función para obtener los detalles de un mantenimiento
    function getMaintenanceDetails(uint256 _maintenanceId) public view returns (MaintenanceRecord memory) {
        return maintenanceRecords[_maintenanceId];
    }

    // Función para obtener los detalles de un vehículo
    function getVehicleDetails(uint256 _vehicleId) public view returns (Vehicle memory) {
        return vehicles[_vehicleId];
    }

    // Función para obtener el estado de un vehículo (si está en mantenimiento o no)
    function isVehicleUnderMaintenance(uint256 _vehicleId) public view returns (bool) {
        return vehicles[_vehicleId].isUnderMaintenance;
    }

    // Función para obtener el ID del próximo mantenimiento
    function getNextMaintenanceId() public view returns (uint256) {
        return maintenanceIdCounter;
    }

    // Función para obtener el ID del próximo vehículo
    function getNextVehicleId() public view returns (uint256) {
        return vehicleIdCounter;
    }
}
