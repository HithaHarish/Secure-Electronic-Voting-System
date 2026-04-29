// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/*
    ---------------------------------------------------------
    ELECTION MANAGER SMART CONTRACT
    Designed for:
    - Admin dashboard (wards, candidates, timing)
    - Verifier dashboard (verify voter by address)
    - Voter voting page (cast vote once)
    ---------------------------------------------------------
*/

contract ElectionManager {

    // -----------------------
    // ADMIN SETUP
    // -----------------------
    address public admin;

    constructor() {
        admin = msg.sender;  // First deployer = Admin
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call this");
        _;
    }


    // ---------------------------------------------------------
    // WARD STRUCTURE
    // ---------------------------------------------------------
    struct Ward {
        uint number;
        string name;
        string district;
        uint population;
        string verifierName;
    }

    Ward[] public allWards;


    // ---------------------------------------------------------
    // CANDIDATE STRUCTURE
    // ---------------------------------------------------------
    struct Candidate {
        uint id;            // auto-index
        string name;        // full_name
        string party;
        uint ward;          // ward number they belong to
        uint voteCount;
    }

    // wardNumber => array of candidates
    mapping(uint => Candidate[]) public wardCandidates;


    // ---------------------------------------------------------
    // VOTER STORAGE
    // ---------------------------------------------------------
    mapping(address => bool) public isVerified;  // set by verifier
    mapping(address => bool) public hasVoted;    // prevents double voting
    mapping(address => uint) public voterWard;   // ward assigned after verification


    // ---------------------------------------------------------
    // ELECTION TIMING
    // ---------------------------------------------------------
    uint public startTime;
    uint public endTime;
    bool public electionActive = false;


    // ---------------------------------------------------------
    // ADMIN FUNCTIONS
    // ---------------------------------------------------------

    function addWard(
        uint _num,
        string memory _name,
        string memory _district,
        uint _population,
        string memory _verifierName
    ) public onlyAdmin {
        allWards.push(
            Ward(_num, _name, _district, _population, _verifierName)
        );
    }

    function addCandidate(
        string memory _fullName,
        string memory _party,
        uint _ward
    ) public onlyAdmin {
        wardCandidates[_ward].push(
            Candidate({
                id: wardCandidates[_ward].length,
                name: _fullName,
                party: _party,
                ward: _ward,
                voteCount: 0
            })
        );
    }

    function startElection(uint _startTimestamp, uint _endTimestamp)
        public
        onlyAdmin
    {
        require(_startTimestamp < _endTimestamp, "Invalid time range");

        startTime = _startTimestamp;
        endTime = _endTimestamp;
        electionActive = true;
    }

    function endElection() public onlyAdmin {
        electionActive = false;
    }


    // ---------------------------------------------------------
    // VERIFIER FUNCTION
    // ---------------------------------------------------------
    function verifyVoter(address voter, uint wardNumber) public {
        // NOTE: You can convert this later to restrict by ward verifier address
        isVerified[voter] = true;
        voterWard[voter] = wardNumber;
    }


    // ---------------------------------------------------------
    // VOTER ACTION
    // ---------------------------------------------------------
    function castVote(uint wardNumber, uint candidateId) public {
        require(electionActive, "Election is not active");
        require(
            block.timestamp >= startTime &&
            block.timestamp <= endTime,
            "Not within voting time"
        );

        require(isVerified[msg.sender], "Voter not verified");
        require(!hasVoted[msg.sender], "Already voted");
        require(voterWard[msg.sender] == wardNumber, "Wrong ward");

        // Increment vote count
        wardCandidates[wardNumber][candidateId].voteCount++;

        // Mark voter as having voted
        hasVoted[msg.sender] = true;
    }


    // ---------------------------------------------------------
    // VIEW FUNCTIONS
    // ---------------------------------------------------------
    function getCandidates(uint wardNumber)
        public
        view
        returns (Candidate[] memory)
    {
        return wardCandidates[wardNumber];
    }

    function getAllWards()
        public
        view
        returns (Ward[] memory)
    {
        return allWards;
    }
}
