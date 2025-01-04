// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TripContract {

    // Estructura de viaje
    struct Trip {
        uint256 tripId;
        address customer;
        address driver;
        string startLocation;
        string endLocation;
        uint256 fare;
        uint256 startTime;
        uint256 endTime;
        string status; // "Pending", "In Progress", "Completed"
        uint256 passengers; // Número de pasajeros
        uint256 packages;   // Número de paquetes (si es vehículo de carga)
        bool isExpress;     // Si es un viaje Express (solo un pasajero o familia)
    }

    // Estructura de vehículo
    struct Vehicle {
        uint256 capacity;     // Capacidad total de pasajeros o volumen de carga
        uint256 vehicleType;  // 1 = Passenger, 2 = Cargo
        uint256 minPassengers; // Mínimo de pasajeros requeridos para viajes compartidos
        uint256 minPackages;  // Mínimo de paquetes requeridos para vehículos de carga
        uint256 minCargoVolume; // Mínimo volumen de carga requerido para vehículos de carga
    }

    // Estructura para los parámetros de asignación de viaje
    struct TripDetails {
        address driver;
        address customer;
        uint256 vehicleId;
        string startLocation;
        string endLocation;
        uint256 fare;
        uint256 passengers;
        uint256 packages;
    }

    // Mapeo de ID de viaje a viajes
    mapping(uint256 => Trip) public trips;

    // Mapeo de ID de vehículo a vehículos
    mapping(uint256 => Vehicle) public vehicles;

    // Contadores de viajes y vehículos
    uint256 public tripIdCounter;
    uint256 public vehicleIdCounter;

    // Mapeo de disponibilidad de conductores
    mapping(address => bool) public availableDrivers;

    // Eventos
    event TripAssigned(uint256 indexed tripId, address indexed customer, address indexed driver, string startLocation, string endLocation, uint256 fare);
    event TripStarted(uint256 indexed tripId, uint256 startTime);
    event TripCompleted(uint256 indexed tripId, uint256 endTime, uint256 fare);

    // Modificadores
    modifier onlyAvailableDriver(address _driver) {
        require(availableDrivers[_driver], "Driver is not available for new trips.");
        _;
    }

    modifier tripExists(uint256 _tripId) {
        require(trips[_tripId].tripId != 0, "Trip does not exist.");
        _;
    }

    modifier vehicleCapacityValid(uint256 _vehicleId, uint256 _passengers, uint256 _packages) {
        Vehicle memory vehicle = vehicles[_vehicleId];

        if(vehicle.vehicleType == 1) { // Vehículo de pasajeros
            require(_passengers >= vehicle.minPassengers && _passengers <= vehicle.capacity, "Invalid number of passengers for this vehicle.");
        } else if(vehicle.vehicleType == 2) { // Vehículo de carga
            require(_packages >= vehicle.minPackages && _packages <= vehicle.capacity, "Invalid number of packages for this vehicle.");
        }
        _;
    }

    // Constructor
    constructor() {
        tripIdCounter = 1;  // Inicia con el primer ID de viaje
        vehicleIdCounter = 1; // Inicia con el primer ID de vehículo
    }

    // Función para registrar un vehículo
    function registerVehicle(uint256 _capacity, uint256 _vehicleType, uint256 _minPassengers, uint256 _minPackages, uint256 _minCargoVolume) public {
        vehicles[vehicleIdCounter++] = Vehicle({
            capacity: _capacity,
            vehicleType: _vehicleType,
            minPassengers: _minPassengers,
            minPackages: _minPackages,
            minCargoVolume: _minCargoVolume
        });
    }

    // Función para asignar un viaje a un conductor
    function assignTrip(TripDetails memory details) 
        public 
        onlyAvailableDriver(details.driver) 
        vehicleCapacityValid(details.vehicleId, details.passengers, details.packages)
    {
        uint256 newTripId = tripIdCounter++;

        // Determinamos si el viaje es "Express"
        bool isExpress = details.passengers == 1 || details.packages == 0;  // Si hay solo un pasajero o sin carga, es Express

        // Crear un nuevo viaje
        trips[newTripId] = Trip({
            tripId: newTripId,
            customer: details.customer,
            driver: details.driver,
            startLocation: details.startLocation,
            endLocation: details.endLocation,
            fare: details.fare,
            startTime: 0,
            endTime: 0,
            status: "Pending",
            passengers: details.passengers,
            packages: details.packages,
            isExpress: isExpress
        });

        // Emitir el evento de asignación de viaje
        emit TripAssigned(newTripId, details.customer, details.driver, details.startLocation, details.endLocation, details.fare);
    }

    // Función para iniciar el viaje
    function startTrip(uint256 _tripId) public tripExists(_tripId) {
        Trip storage trip = trips[_tripId];
        
        require(msg.sender == trip.driver, "Only the driver can start the trip.");
        require(keccak256(bytes(trip.status)) == keccak256(bytes("Pending")), "Trip already started or completed.");

        trip.startTime = block.timestamp;
        trip.status = "In Progress";

        // Emitir el evento de inicio de viaje
        emit TripStarted(_tripId, trip.startTime);
    }

    // Función para finalizar el viaje
    function completeTrip(uint256 _tripId) public tripExists(_tripId) {
        Trip storage trip = trips[_tripId];
        
        require(msg.sender == trip.driver, "Only the driver can complete the trip.");
        require(keccak256(bytes(trip.status)) == keccak256(bytes("In Progress")), "Trip is not in progress.");

        trip.endTime = block.timestamp;
        trip.status = "Completed";

        // Emitir el evento de finalización de viaje
        emit TripCompleted(_tripId, trip.endTime, trip.fare);
    }

    // Función para marcar un conductor como disponible
    function setDriverAvailability(address _driver, bool _isAvailable) public {
        availableDrivers[_driver] = _isAvailable;
    }

    // Función para obtener detalles de un viaje
    function getTripDetails(uint256 _tripId) public view returns (Trip memory) {
        return trips[_tripId];
    }

    // Función para obtener detalles de un vehículo
    function getVehicleDetails(uint256 _vehicleId) public view returns (Vehicle memory) {
        return vehicles[_vehicleId];
    }

    // Función para obtener el estado de disponibilidad de un conductor
    function isDriverAvailable(address _driver) public view returns (bool) {
        return availableDrivers[_driver];
    }

    // Función para obtener el ID del próximo viaje
    function getNextTripId() public view returns (uint256) {
        return tripIdCounter;
    }

    // Función para obtener el ID del próximo vehículo
    function getNextVehicleId() public view returns (uint256) {
        return vehicleIdCounter;
    }
}
