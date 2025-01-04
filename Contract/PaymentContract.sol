// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PaymentContract {
    // --- Sección de Pagos ---
    struct Payment {
        uint256 tripId;
        address customer;
        address driver;
        uint256 amount;
        uint256 timestamp;
        bool isPaid;
    }

    uint256 public tripIdCounter = 1;
    uint256 public serviceFeePercent = 12;  // Porcentaje de tarifa de servicio
    address public admin;
    mapping(uint256 => Payment) public payments;

    // --- Eventos ---
    event PaymentMade(
        uint256 indexed tripId,
        address indexed customer,
        address indexed driver,
        uint256 amount,
        uint256 serviceFee
    );

    // --- Constructor ---
    constructor() {
        admin = msg.sender;
    }

    // --- Funciones de Pagos ---
    function makePayment(address _driver) public payable {
        uint256 _amount = msg.value;  // El monto es la cantidad de Ether enviado
        require(_amount > 0, "Payment amount must be greater than 0");
        require(_driver != msg.sender, "Cannot pay yourself");

        uint256 serviceFee = (_amount * serviceFeePercent) / 100;
        uint256 driverPayment = _amount - serviceFee;

        payments[tripIdCounter] = Payment({
            tripId: tripIdCounter,
            customer: msg.sender,
            driver: _driver,
            amount: _amount,
            timestamp: block.timestamp,
            isPaid: true
        });

        // Enviar la tarifa de servicio al administrador
        payable(admin).transfer(serviceFee);
        // Enviar el pago al conductor
        payable(_driver).transfer(driverPayment);

        emit PaymentMade(tripIdCounter, msg.sender, _driver, _amount, serviceFee);

        tripIdCounter++;
    }

    function getPaymentDetails(uint256 _tripId) public view returns (Payment memory) {
        return payments[_tripId];
    }

    function updateServiceFee(uint256 _newFee) public {
        require(msg.sender == admin, "Only admin can update the service fee");
        require(_newFee <= 100, "Fee cannot exceed 100%");
        serviceFeePercent = _newFee;
    }
}
