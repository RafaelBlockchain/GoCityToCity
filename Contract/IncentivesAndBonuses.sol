// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract IncentivesAndBonuses {

    // Estructura de bonificación
    struct Bonus {
        uint256 amount;
        uint256 threshold; // Umbral para recibir la bonificación (por ejemplo, cantidad de viajes)
        bool active;
    }

    // Estructura de usuario
    struct User {
        uint256 totalTrips;
        uint256 totalRating; // Calificación total
        uint256 lastBonusTimestamp;
    }

    // Dirección del token ERC20 o BEP20 de recompensas
    IERC20 public rewardToken;

    // Mapeo de usuarios y su información
    mapping(address => User) public users;

    // Mapeo de bonificaciones
    mapping(uint256 => Bonus) public bonuses;
    
    // Contador de bonificaciones
    uint256 public bonusIdCounter;

    // Eventos
    event RewardClaimed(address indexed user, uint256 amount, uint256 bonusId);
    event NewBonusCreated(uint256 indexed bonusId, uint256 amount, uint256 threshold);

    // Constructor
    constructor(address _rewardToken) {
        rewardToken = IERC20(_rewardToken);
        bonusIdCounter = 1;
    }

    // Función para crear una nueva bonificación
    function createBonus(uint256 _amount, uint256 _threshold) public {
        require(_amount > 0, "Bonus amount must be greater than zero.");
        require(_threshold > 0, "Threshold must be greater than zero.");

        uint256 newBonusId = bonusIdCounter++;

        bonuses[newBonusId] = Bonus({
            amount: _amount,
            threshold: _threshold,
            active: true
        });

        emit NewBonusCreated(newBonusId, _amount, _threshold);
    }

    // Función para registrar un viaje realizado por un usuario
    function registerTrip(address _user) public {
        require(_user != address(0), "Invalid user address.");

        // Incrementar el total de viajes
        users[_user].totalTrips++;

        // Verificar si el usuario ha alcanzado un umbral para recibir bonificación
        checkBonusEligibility(_user);
    }

    // Función para registrar una calificación positiva para un usuario
    function registerRating(address _user, uint256 _rating) public {
        require(_user != address(0), "Invalid user address.");
        require(_rating > 0, "Rating must be positive.");

        // Incrementar la calificación total
        users[_user].totalRating += _rating;

        // Verificar si el usuario ha alcanzado un umbral para recibir bonificación
        checkBonusEligibility(_user);
    }

    // Función para verificar si el usuario es elegible para recibir una bonificación
    function checkBonusEligibility(address _user) internal {
        uint256 bonusId;
        uint256 bonusAmount;
        
        // Buscar las bonificaciones activas que el usuario haya alcanzado
        for (uint256 i = 1; i < bonusIdCounter; i++) {
            if (bonuses[i].active) {
                if (users[_user].totalTrips >= bonuses[i].threshold) {
                    bonusId = i;
                    bonusAmount = bonuses[i].amount;
                    break;
                }
            }
        }

        if (bonusAmount > 0) {
            claimBonus(_user, bonusId, bonusAmount);
        }
    }

    // Función para reclamar una bonificación
    function claimBonus(address _user, uint256 _bonusId, uint256 _amount) internal {
        require(_user != address(0), "Invalid user address.");
        require(_amount > 0, "Invalid bonus amount.");
        
        // Transferir tokens de recompensa al usuario
        require(rewardToken.transfer(_user, _amount), "Transfer failed.");

        // Emitir evento
        emit RewardClaimed(_user, _amount, _bonusId);

        // Actualizar el último tiempo de bonificación
        users[_user].lastBonusTimestamp = block.timestamp;
    }

    // Función para desactivar una bonificación
    function deactivateBonus(uint256 _bonusId) public {
        require(bonuses[_bonusId].active, "Bonus is already inactive.");
        bonuses[_bonusId].active = false;
    }

    // Función para ver los detalles de un bono específico
    function getBonusDetails(uint256 _bonusId) public view returns (uint256 amount, uint256 threshold, bool active) {
        Bonus memory bonus = bonuses[_bonusId];
        return (bonus.amount, bonus.threshold, bonus.active);
    }

    // Función para obtener la información del usuario
    function getUserInfo(address _user) public view returns (uint256 totalTrips, uint256 totalRating, uint256 lastBonusTimestamp) {
        User memory user = users[_user];
        return (user.totalTrips, user.totalRating, user.lastBonusTimestamp);
    }
}
