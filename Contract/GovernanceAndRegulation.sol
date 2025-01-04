// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract GovernanceAndRegulation {

    // Estructura de propuesta de gobernanza
    struct Proposal {
        uint256 proposalId;
        string description;
        uint256 startTime;
        uint256 endTime;
        uint256 votesFor;
        uint256 votesAgainst;
        bool executed;
        bool isActive;
    }

    // Estructura de votación
    struct Voter {
        bool hasVoted;
        bool vote;
    }

    // Mapeo de propuestas
    mapping(uint256 => Proposal) public proposals;
    // Mapeo de votantes por propuesta
    mapping(uint256 => mapping(address => Voter)) public voters;

    // Dirección del administrador de la plataforma
    address public platformAdmin;
    // Contador de propuestas
    uint256 public proposalIdCounter;

    // Eventos
    event ProposalCreated(uint256 indexed proposalId, string description, uint256 startTime, uint256 endTime);
    event VoteCast(address indexed voter, uint256 indexed proposalId, bool vote);
    event ProposalExecuted(uint256 indexed proposalId, bool success);

    // Modificadores
    modifier onlyAdmin() {
        require(msg.sender == platformAdmin, "Only admin can perform this action.");
        _;
    }

    modifier proposalExists(uint256 _proposalId) {
        require(proposals[_proposalId].proposalId != 0, "Proposal does not exist.");
        _;
    }

    modifier proposalActive(uint256 _proposalId) {
        require(proposals[_proposalId].isActive, "Proposal is not active.");
        _;
    }

    modifier proposalClosed(uint256 _proposalId) {
        require(block.timestamp > proposals[_proposalId].endTime, "Proposal voting period is not over.");
        _;
    }

    // Constructor
    constructor(address _platformAdmin) {
        platformAdmin = _platformAdmin;
        proposalIdCounter = 1;
    }

    // Función para crear una nueva propuesta
    function createProposal(string memory _description, uint256 _durationInMinutes) public onlyAdmin {
        uint256 newProposalId = proposalIdCounter++;

        uint256 startTime = block.timestamp;
        uint256 endTime = startTime + _durationInMinutes * 1 minutes;

        proposals[newProposalId] = Proposal({
            proposalId: newProposalId,
            description: _description,
            startTime: startTime,
            endTime: endTime,
            votesFor: 0,
            votesAgainst: 0,
            executed: false,
            isActive: true
        });

        emit ProposalCreated(newProposalId, _description, startTime, endTime);
    }

    // Función para votar en una propuesta
    function voteOnProposal(uint256 _proposalId, bool _vote) public proposalExists(_proposalId) proposalActive(_proposalId) {
        require(!voters[_proposalId][msg.sender].hasVoted, "You have already voted.");

        voters[_proposalId][msg.sender].hasVoted = true;
        voters[_proposalId][msg.sender].vote = _vote;

        if (_vote) {
            proposals[_proposalId].votesFor++;
        } else {
            proposals[_proposalId].votesAgainst++;
        }

        emit VoteCast(msg.sender, _proposalId, _vote);
    }

    // Función para ejecutar una propuesta aprobada
    function executeProposal(uint256 _proposalId) public proposalExists(_proposalId) proposalClosed(_proposalId) {
        Proposal storage proposal = proposals[_proposalId];

        require(!proposal.executed, "Proposal has already been executed.");

        bool success = false;

        // Evaluar si la propuesta fue aprobada
        if (proposal.votesFor > proposal.votesAgainst) {
            // Si la propuesta fue aprobada, realizar las acciones necesarias
            success = true;

            // Aquí puedes agregar la lógica para aplicar los cambios según la propuesta
            // Ejemplo: cambio de tarifas, ajustes en las políticas, etc.
        }

        proposal.executed = true;
        proposal.isActive = false;

        emit ProposalExecuted(_proposalId, success);
    }

    // Función para desactivar una propuesta antes de que finalice el tiempo de votación
    function cancelProposal(uint256 _proposalId) public onlyAdmin proposalExists(_proposalId) {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.isActive, "Proposal is already closed.");

        proposal.isActive = false;
        emit ProposalExecuted(_proposalId, false);
    }

    // Función para obtener el estado de una propuesta
    function getProposalStatus(uint256 _proposalId) public view proposalExists(_proposalId) returns (string memory) {
        Proposal storage proposal = proposals[_proposalId];

        if (proposal.isActive) {
            return "Active";
        } else if (proposal.executed) {
            return "Executed";
        } else {
            return "Closed";
        }
    }

    // Función para verificar si un usuario ha votado en una propuesta
    function hasVoted(uint256 _proposalId, address _voter) public view proposalExists(_proposalId) returns (bool) {
        return voters[_proposalId][_voter].hasVoted;
    }

    // Función para verificar el voto de un usuario
    function getVote(uint256 _proposalId, address _voter) public view proposalExists(_proposalId) returns (bool) {
        return voters[_proposalId][_voter].vote;
    }

    // Función para obtener los resultados de una propuesta
    function getProposalResults(uint256 _proposalId) public view proposalExists(_proposalId) returns (uint256 votesFor, uint256 votesAgainst) {
        Proposal storage proposal = proposals[_proposalId];
        return (proposal.votesFor, proposal.votesAgainst);
    }

    // Función para verificar las regulaciones locales
    function verifyLocalRegulation(address, string memory) public view onlyAdmin returns (bool) {
        // Aquí se puede integrar la lógica para verificar las regulaciones locales
        // Ejemplo: validación de licencia de operación de un conductor
        return true; // Simulación de verificación exitosa
    }
}
