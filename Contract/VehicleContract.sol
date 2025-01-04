// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VehicleContract {
    // Estructura de vehículo
    struct Vehicle {
        uint256 capacity;     // Capacidad total de pasajeros o volumen de carga
        uint256 vehicleType;  // 1 = Passenger, 2 = Cargo
        uint256 minPassengers; // Mínimo de pasajeros requeridos para viajes compartidos
        uint256 minPackages;  // Mínimo de paquetes requeridos para vehículos de carga
        uint256 minCargoVolume; // Mínimo volumen de carga requerido para vehículos de carga
    }

    // Mapeo de ID de vehículo a vehículos
    mapping(uint256 => Vehicle) public vehicles;
    
    // Contador de vehículos
    uint256 public vehicleIdCounter;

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

    // Función para obtener detalles de un vehículo
    function getVehicleDetails(uint256 _vehicleId) public view returns (Vehicle memory) {
        return vehicles[_vehicleId];
    }

    // Función para obtener el ID del próximo vehículo
    function getNextVehicleId() public view returns (uint256) {
        return vehicleIdCounter;
    }
}
