// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IOracle {
    // Interface para obtener datos de rutas y distancia
    function getRouteDistance(address origin, address destination) external view returns (uint256 distance);
}

contract FleetManagement {

    // Estructura de tipo de vehículo
    enum VehicleType { Passenger, Cargo }

    struct Vehicle {
        uint256 vehicleId;
        string model;
        VehicleType vehicleType;
        uint256 capacity;  // Número de pasajeros o capacidad de carga en kg
        bool isAvailable;
        address assignedTo;
        uint256 lastMaintenance;
        uint256 pricePerUnit; // Precio por unidad de capacidad, dependiendo del tipo de vehículo
        bool isInsured;  // Verificación de seguro
    }

    // Estructura para los contratos de seguro
    struct Insurance {
        uint256 vehicleId;
        uint256 insuranceAmount;
        uint256 insuranceExpiration; // Fecha de expiración del seguro
    }

    // Estructura para viajes y tarifas
    struct Trip {
        uint256 tripId;
        uint256 vehicleId;
        address customer;
        uint256 distance; // Distancia en kilómetros
        uint256 price; // Precio calculado para el viaje
        bool isCompleted;
    }

    // Mapeos
    mapping(uint256 => Vehicle) public vehicles;
    mapping(uint256 => Insurance) public insurances;
    mapping(uint256 => Trip) public trips;

    // Dirección del oráculo de rutas
    IOracle public oracle;

    // Eventos
    event VehicleRegistered(uint256 indexed vehicleId, string model, VehicleType vehicleType, uint256 capacity);
    event VehicleAssigned(uint256 indexed vehicleId, address indexed assignedTo);
    event VehicleStatusUpdated(uint256 indexed vehicleId, bool isAvailable);
    event VehicleInsuranceUpdated(uint256 indexed vehicleId, uint256 insuranceAmount, uint256 insuranceExpiration);
    event TripCreated(uint256 indexed tripId, uint256 indexed vehicleId, address indexed customer, uint256 price);
    event TripCompleted(uint256 indexed tripId);

    // Función para registrar un vehículo
    function registerVehicle(uint256 _vehicleId, string memory _model, VehicleType _vehicleType, uint256 _capacity, uint256 _pricePerUnit) public {
        require(bytes(_model).length > 0, "Model cannot be empty");
        require(vehicles[_vehicleId].vehicleId == 0, "Vehicle already registered");
        require(_capacity > 0, "Capacity must be greater than zero");

        vehicles[_vehicleId] = Vehicle({
            vehicleId: _vehicleId,
            model: _model,
            vehicleType: _vehicleType,
            capacity: _capacity,
            isAvailable: true,
            assignedTo: address(0),
            lastMaintenance: block.timestamp,
            pricePerUnit: _pricePerUnit,
            isInsured: false
        });

        emit VehicleRegistered(_vehicleId, _model, _vehicleType, _capacity);
    }

    // Función para asignar un vehículo a un viaje
    function assignVehicle(uint256 _vehicleId, address _assignedTo) public {
        require(vehicles[_vehicleId].vehicleId != 0, "Vehicle does not exist");
        require(vehicles[_vehicleId].isAvailable, "Vehicle is not available");
        require(vehicles[_vehicleId].isInsured, "Vehicle is not insured");
        
        vehicles[_vehicleId].assignedTo = _assignedTo;
        vehicles[_vehicleId].isAvailable = false;

        emit VehicleAssigned(_vehicleId, _assignedTo);
    }

    // Función para devolver un vehículo
    function returnVehicle(uint256 _vehicleId) public {
        require(vehicles[_vehicleId].vehicleId != 0, "Vehicle does not exist");
        require(!vehicles[_vehicleId].isAvailable, "Vehicle is already available");

        vehicles[_vehicleId].assignedTo = address(0);
        vehicles[_vehicleId].isAvailable = true;

        emit VehicleStatusUpdated(_vehicleId, true);
    }

    // Función para registrar un seguro para un vehículo
    function updateInsurance(uint256 _vehicleId, uint256 _insuranceAmount, uint256 _insuranceExpiration) public {
        require(vehicles[_vehicleId].vehicleId != 0, "Vehicle does not exist");
        require(_insuranceAmount > 0, "Insurance amount must be greater than zero");

        insurances[_vehicleId] = Insurance({
            vehicleId: _vehicleId,
            insuranceAmount: _insuranceAmount,
            insuranceExpiration: _insuranceExpiration
        });

        vehicles[_vehicleId].isInsured = true;

        emit VehicleInsuranceUpdated(_vehicleId, _insuranceAmount, _insuranceExpiration);
    }

    // Función para calcular el precio de un viaje
    function calculatePrice(uint256 _vehicleId, uint256 _distance) public view returns (uint256) {
        require(vehicles[_vehicleId].vehicleId != 0, "Vehicle does not exist");
        require(vehicles[_vehicleId].isAvailable, "Vehicle is not available");

        // Precio por unidad de capacidad dependiendo del tipo de vehículo
        uint256 pricePerUnit = vehicles[_vehicleId].pricePerUnit;

        // Aplicación de tarifas dinámicas basadas en el horario (puedes personalizar según tus necesidades)
        uint256 dynamicPriceMultiplier = getDynamicPriceMultiplier();
        
        // Retorno del precio basado en la distancia y el multiplicador de precio
        return (pricePerUnit * _distance * dynamicPriceMultiplier);
    }

    // Función para obtener el multiplicador de precio dinámico (puedes ajustarlo según la demanda, hora, etc.)
    function getDynamicPriceMultiplier() public view returns (uint256) {
        // Lógica para precios dinámicos (ejemplo simple de multiplicador)
        uint256 hour = (block.timestamp / 60 / 60) % 24;
        if (hour >= 18 && hour <= 22) {
            return 2; // Hora pico
        } else {
            return 1; // Hora baja demanda
        }
    }

    // Función para crear un viaje
    function createTrip(uint256 _vehicleId, address _customer, address _origin, address _destination) public {
        uint256 distance = oracle.getRouteDistance(_origin, _destination);  // Obtener distancia desde el oráculo
        uint256 price = calculatePrice(_vehicleId, distance);

        uint256 tripId = uint256(keccak256(abi.encodePacked(_vehicleId, _customer, block.timestamp)));

        trips[tripId] = Trip({
            tripId: tripId,
            vehicleId: _vehicleId,
            customer: _customer,
            distance: distance,
            price: price,
            isCompleted: false
        });

        emit TripCreated(tripId, _vehicleId, _customer, price);
    }

    // Función para completar un viaje
    function completeTrip(uint256 _tripId) public {
        require(trips[_tripId].tripId != 0, "Trip does not exist");
        require(!trips[_tripId].isCompleted, "Trip already completed");

        trips[_tripId].isCompleted = true;

        emit TripCompleted(_tripId);
    }

    // Función para consultar el estado de un vehículo
    function getVehicleStatus(uint256 _vehicleId) public view returns (bool isAvailable, address assignedTo, uint256 lastMaintenance) {
        require(vehicles[_vehicleId].vehicleId != 0, "Vehicle does not exist");

        Vehicle memory vehicle = vehicles[_vehicleId];
        return (vehicle.isAvailable, vehicle.assignedTo, vehicle.lastMaintenance);
    }

    // Función para consultar detalles de un viaje
    function getTripDetails(uint256 _tripId) public view returns (uint256 vehicleId, address customer, uint256 distance, uint256 price, bool isCompleted) {
        require(trips[_tripId].tripId != 0, "Trip does not exist");

        Trip memory trip = trips[_tripId];
        return (trip.vehicleId, trip.customer, trip.distance, trip.price, trip.isCompleted);
    }

    // Función para configurar el oráculo (solo el dueño del contrato puede hacerlo)
    function setOracle(address _oracleAddress) public {
        oracle = IOracle(_oracleAddress);
    }
}
