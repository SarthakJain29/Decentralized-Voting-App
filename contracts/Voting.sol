// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

contract Voting {

    address public owner;
    constructor() {
        owner = msg.sender;  //this will set owner as the address of owner who deploys the contract
    }
    modifier onlyOwner() {  //modifier to check if owner is running the function
        require(msg.sender == owner, "Not authorized");
        _;
}


    event CandidateAdded(string name);
    event VoteCasted(address voter, uint candidateId);

    struct Candidate{
        string name;
        uint id;
        uint voteCount;
    }

    Candidate[] private candidates; //array of candidates

    mapping(address => bool) public trackVotes;  //to track who has voted
    mapping(address => bool) public isEligible;  //to track who is eligible to vote

    function addCandidate(string memory _name) external onlyOwner{  
        uint id = candidates.length;
        candidates.push(Candidate(_name, id, 0));    //adding candidate to the array 
        emit CandidateAdded(_name);
    }

    function register() external {
        require(!isEligible[msg.sender], "Already registered");   
            isEligible[msg.sender] = true;    //making voter eligible
    }

    function getCandidates() external view returns (string[] memory names,uint[] memory ids,uint[] memory voteCounts) {
    uint length = candidates.length;
    names = new string[](length);
    ids = new uint[](length);
    voteCounts = new uint[](length);

    for (uint i = 0; i < length; i++) {
        Candidate storage candidate = candidates[i];
        names[i] = candidate.name;
        ids[i] = candidate.id;
        voteCounts[i] = candidate.voteCount;
    }
}

    function vote(uint _candidateId) external{   //for voting
        require(!trackVotes[msg.sender], "Already voted");
        require(isEligible[msg.sender], "Not eligible to vote");
        require(_candidateId < candidates.length, "Invalid candidate");
        candidates[_candidateId].voteCount++;    //increasing vote vount
        trackVotes[msg.sender] = true; //marking voter as hasVoted
        emit VoteCasted(msg.sender, _candidateId);   //triggering event
    }

    function getTopCandidate() external view returns(uint id, string memory name, uint voteCount){
        require(candidates.length > 0, "No candidates available");
        uint maxVotes = 0;
        uint topId = 0;

        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                topId = i;
            }
        }

        Candidate memory winner = candidates[topId];
        return (winner.id, winner.name, winner.voteCount);
    }

}