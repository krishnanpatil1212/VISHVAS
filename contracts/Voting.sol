// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title VISHVAS prototype voting contract
/// @notice Educational testnet prototype only. Not suitable for public elections.
contract Voting {
    address public immutable owner;

    enum ElectionState { Pending, Started, Ended }
    ElectionState public electionState;

    struct Candidate {
        uint256 id;
        string name;
        uint256 voteCount;
    }

    struct Voter {
        bool isRegistered;
        bool hasVoted;
    }

    Candidate[] private candidates;
    mapping(address => Voter) public voters;

    event CandidateAdded(uint256 indexed candidateId, string name);
    event VoterRegistered(address indexed voter);
    event ElectionStateChanged(ElectionState previousState, ElectionState newState);
    event VoteCast(uint256 indexed candidateId);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only election administrator");
        _;
    }

    modifier inState(ElectionState expected) {
        require(electionState == expected, "Election is not in required state");
        _;
    }

    constructor() {
        owner = msg.sender;
        electionState = ElectionState.Pending;
        _addCandidate("Alok Sharma");
        _addCandidate("Bhumi Patel");
        _addCandidate("Chirag Singh");
        _addCandidate("Deepa Verma");
    }

    function _addCandidate(string memory name) internal {
        require(bytes(name).length > 0, "Candidate name required");
        uint256 id = candidates.length;
        candidates.push(Candidate({id: id, name: name, voteCount: 0}));
        emit CandidateAdded(id, name);
    }

    function addCandidate(string calldata name)
        external onlyOwner inState(ElectionState.Pending)
    {
        _addCandidate(name);
    }

    function registerVoters(address[] calldata voterAddresses)
        external onlyOwner inState(ElectionState.Pending)
    {
        require(voterAddresses.length > 0, "No voter addresses supplied");
        for (uint256 i = 0; i < voterAddresses.length; i++) {
            address voter = voterAddresses[i];
            require(voter != address(0), "Invalid voter address");
            require(!voters[voter].isRegistered, "Voter already registered");
            voters[voter] = Voter({isRegistered: true, hasVoted: false});
            emit VoterRegistered(voter);
        }
    }

    function startElection() external onlyOwner inState(ElectionState.Pending) {
        require(candidates.length >= 2, "At least two candidates required");
        _changeState(ElectionState.Started);
    }

    function endElection() external onlyOwner inState(ElectionState.Started) {
        _changeState(ElectionState.Ended);
    }

    function _changeState(ElectionState newState) internal {
        ElectionState oldState = electionState;
        electionState = newState;
        emit ElectionStateChanged(oldState, newState);
    }

    function vote(uint256 candidateId) external inState(ElectionState.Started) {
        Voter storage voter = voters[msg.sender];
        require(voter.isRegistered, "Voter is not registered");
        require(!voter.hasVoted, "Voter has already voted");
        require(candidateId < candidates.length, "Invalid candidate");

        voter.hasVoted = true;
        candidates[candidateId].voteCount += 1;
        emit VoteCast(candidateId);
    }

    function getNumberOfCandidates() external view returns (uint256) {
        return candidates.length;
    }

    function getCandidateDetails(uint256 candidateId)
        external view returns (uint256 id, string memory name, uint256 voteCount)
    {
        require(candidateId < candidates.length, "Invalid candidate");
        Candidate storage candidate = candidates[candidateId];
        return (candidate.id, candidate.name, candidate.voteCount);
    }
}
