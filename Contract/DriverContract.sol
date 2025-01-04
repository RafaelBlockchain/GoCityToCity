// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DriverContract {
    // Mapeo de disponibilidad de conductores
    mapping(address => bool) public availableDrivers;

    // Función para marcar un conductor como disponible
    function setDriverAvailability(address _driver, bool _isAvailable) public {
        availableDrivers[_driver] = _isAvailable;
    }

    // Función para obtener el estado de disponibilidad de un conductor
    function isDriverAvailable(address _driver) public view returns (bool) {
        return availableDrivers[_driver];
    }
}
