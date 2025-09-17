// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Voting} from "../contracts/Voting.sol"; // adjust path if needed

contract VotingTest is Test {
    Voting voting;
    address owner = address(this); // deploying contract
    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        voting = new Voting(); // msg.sender here = this contract
    }

    // --- Owner & Access Control ---
    function test_OwnerIsDeployer() public view {
        assertEq(voting.owner(), owner, "Owner should be deployer");
    }

    function testOnlyOwnerCanAddCandidate() public {
        // Owner can add candidate
        voting.addCandidate("Alice");

        // Non-owner should revert
        vm.prank(alice);
        vm.expectRevert("Not authorized");
        voting.addCandidate("Bob");
    }

    // --- Candidate Management ---
    function test_AddCandidateEmitsEvent() public {
        vm.expectEmit(true, false, false, true);
        emit Voting.CandidateAdded("Alice");
        voting.addCandidate("Alice");
    }

    function test_GetCandidatesAfterAdding() public {
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");

        (string[] memory names, uint[] memory ids, uint[] memory votes) = voting.getCandidates();

        assertEq(names.length, 2);
        assertEq(names[0], "Alice");
        assertEq(names[1], "Bob");
        assertEq(ids[0], 0);
        assertEq(ids[1], 1);
        assertEq(votes[0], 0);
        assertEq(votes[1], 0);
    }

    // --- Registration ---
    function test_Register() public {
        vm.prank(alice);
        voting.register();
        assertTrue(voting.isEligible(alice), "Alice should be registered");
    }

    function test_CannotRegisterTwice() public {
        vm.prank(alice);
        voting.register();

        vm.prank(alice);
        vm.expectRevert("Already registered");
        voting.register();
    }

    // --- Voting ---
    function test_VoteFlow() public {
        voting.addCandidate("Alice");

        vm.prank(alice);
        voting.register();

        vm.expectEmit(true, true, false, true);
        emit Voting.VoteCasted(alice, 0);

        vm.prank(alice);
        voting.vote(0);

        (, , uint[] memory votes) = voting.getCandidates();
        assertEq(votes[0], 1, "Alice should have 1 vote");
        assertTrue(voting.trackVotes(alice), "Alice should be marked as voted");
    }

    function test_CannotVoteWithoutRegistration() public {
        voting.addCandidate("Alice");

        vm.prank(bob);
        vm.expectRevert("Not eligible to vote");
        voting.vote(0);
    }

    function test_CannotVoteTwice() public {
        voting.addCandidate("Alice");

        vm.prank(alice);
        voting.register();

        vm.prank(alice);
        voting.vote(0);

        vm.prank(alice);
        vm.expectRevert("Already voted");
        voting.vote(0);
    }

    function test_InvalidCandidateVoteReverts() public {
        voting.addCandidate("Alice");

        vm.prank(alice);
        voting.register();

        vm.prank(alice);
        vm.expectRevert("Invalid candidate");
        voting.vote(99);
    }

    // --- Winner ---
    function test_GetTopCandidate() public {
        voting.addCandidate("Alice");
        voting.addCandidate("Bob");

        vm.prank(alice);
        voting.register();
        vm.prank(alice);
        voting.vote(0); // Alice votes Alice

        vm.prank(bob);
        voting.register();
        vm.prank(bob);
        voting.vote(1); // Bob votes Bob

        // Tie → first candidate with max votes wins
        (uint id, string memory name, uint votes) = voting.getTopCandidate();
        assertEq(votes, 1);
        assertEq(id, 0);
        assertEq(name, "Alice");
    }

    function test_GetTopCandidateWithNoCandidatesReverts() public {
        vm.expectRevert("No candidates available");
        voting.getTopCandidate();
    }
}
