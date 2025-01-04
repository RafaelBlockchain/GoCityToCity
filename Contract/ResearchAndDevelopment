// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ResearchAndDevelopment {

    // Estructura de proyecto de investigación
    struct ResearchProject {
        uint256 projectId;
        string projectName;
        address researcher;
        uint256 startDate;
        uint256 endDate;
        string description;
        uint256 allocatedFunds;
        uint256 fundsSpent;
        uint256 rewardAmount;
        bool completed;
        string results;  // Resultados del proyecto
    }

    // Mapeo de proyectos de investigación
    mapping(uint256 => ResearchProject) public researchProjects;

    // Contador de proyectos
    uint256 public projectIdCounter;

    // Eventos
    event ResearchProjectCreated(uint256 indexed projectId, address indexed researcher, string projectName, uint256 allocatedFunds);
    event ResearchProjectCompleted(uint256 indexed projectId, string results, uint256 rewardAmount);
    event ResearchFundsUpdated(uint256 indexed projectId, uint256 fundsSpent, uint256 totalFunds);

    // Modificadores
    modifier projectExists(uint256 _projectId) {
        require(researchProjects[_projectId].projectId != 0, "Project does not exist.");
        _;
    }

    // Constructor
    constructor() {
        projectIdCounter = 1;  // Inicia con el primer ID de proyecto
    }

    // Función para crear un nuevo proyecto de investigación
    function createResearchProject(
        string memory _projectName,
        string memory _description,
        uint256 _allocatedFunds,
        uint256 _endDate
    ) public {
        uint256 newProjectId = projectIdCounter++;

        researchProjects[newProjectId] = ResearchProject({
            projectId: newProjectId,
            projectName: _projectName,
            researcher: msg.sender,
            startDate: block.timestamp,
            endDate: _endDate,
            description: _description,
            allocatedFunds: _allocatedFunds,
            fundsSpent: 0,
            rewardAmount: 0,
            completed: false,
            results: ""
        });

        // Emitir evento de creación de proyecto
        emit ResearchProjectCreated(newProjectId, msg.sender, _projectName, _allocatedFunds);
    }

    // Función para actualizar los fondos gastados en un proyecto
    function updateResearchFunds(uint256 _projectId, uint256 _fundsSpent) public projectExists(_projectId) {
        ResearchProject storage project = researchProjects[_projectId];
        require(project.researcher == msg.sender, "Only the researcher can update the funds.");
        require(project.fundsSpent + _fundsSpent <= project.allocatedFunds, "Exceeds allocated funds.");

        project.fundsSpent += _fundsSpent;

        // Emitir evento de actualización de fondos
        emit ResearchFundsUpdated(_projectId, project.fundsSpent, project.allocatedFunds);
    }

    // Función para marcar un proyecto como completado y registrar los resultados
    function completeResearchProject(uint256 _projectId, string memory _results, uint256 _rewardAmount) public projectExists(_projectId) {
        ResearchProject storage project = researchProjects[_projectId];
        require(project.researcher == msg.sender, "Only the researcher can complete the project.");
        require(!project.completed, "Project already completed.");

        // Actualizar el estado del proyecto
        project.completed = true;
        project.results = _results;
        project.rewardAmount = _rewardAmount;

        // Emitir evento de proyecto completado
        emit ResearchProjectCompleted(_projectId, _results, _rewardAmount);
    }

    // Función para obtener los detalles de un proyecto de investigación
    function getResearchProjectDetails(uint256 _projectId) public view returns (ResearchProject memory) {
        return researchProjects[_projectId];
    }

    // Función para obtener el ID del próximo proyecto
    function getNextProjectId() public view returns (uint256) {
        return projectIdCounter;
    }
}
