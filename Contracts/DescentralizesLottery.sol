// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {VRFCoordinatorV2Interface} from "@chainlink/contracts/src/v0.8/vrf/interfaces/VRFCoordinatorV2Interface.sol";
import {VRFConsumerBaseV2} from "@chainlink/contracts/src/v0.8/vrf/VRFConsumerBaseV2.sol";

contract DecentralizedLottery is VRFConsumerBaseV2 {
    address private immutable i_owner;
    VRFCoordinatorV2Interface private immutable i_vrfCoordinator;
    
    bytes32 private immutable i_keyHash;
    uint64 private immutable i_subscriptionId;
    uint32 private constant CALLBACK_GAS_LIMIT = 500000;
    uint16 private constant REQUEST_CONFIRMATIONS = 3; 

    address payable[] public s_players;
    uint256 public immutable i_entryFee;
    
    enum LotteryState { OPEN, CALCULATING_WINNER, CLOSED }
    LotteryState public s_lotteryState;
    
    mapping(uint256 => address) public s_requestIdToWinner;

    event LotteryEntered(address indexed player);
    event RandomWordsRequested(uint256 indexed requestId);
    event WinnerPicked(address indexed winner);

    constructor(
        address vrfCoordinatorV2,
        bytes32 keyHash,
        uint64 subscriptionId,
        uint256 entryFee
    ) VRFConsumerBaseV2(vrfCoordinatorV2) {
        i_vrfCoordinator = VRFCoordinatorV2Interface(vrfCoordinatorV2);
        i_keyHash = keyHash;
        i_subscriptionId = subscriptionId;
        i_entryFee = entryFee;
        s_lotteryState = LotteryState.OPEN; 
        i_owner = msg.sender;
    }

    function enterLottery() public payable {
        require(s_lotteryState == LotteryState.OPEN, "Lottery is not open");
        require(msg.value >= i_entryFee, "Not enough ETH sent");
        
        s_players.push(payable(msg.sender));
        
        emit LotteryEntered(msg.sender);
    }
    
    function endLottery() public onlyOwner returns (uint256 requestId) {
        require(s_lotteryState == LotteryState.OPEN, "Lottery must be OPEN");
        require(s_players.length > 0, "Not enough players");
        
        s_lotteryState = LotteryState.CALCULATING_WINNER;
        
        requestId = i_vrfCoordinator.requestRandomWords(
            i_keyHash,
            i_subscriptionId,
            REQUEST_CONFIRMATIONS,
            CALLBACK_GAS_LIMIT,
            1
        );
        
        s_requestIdToWinner[requestId] = address(0); 

        emit RandomWordsRequested(requestId);
        return requestId;
    }
    
    function fulfillRandomWords(
        uint256 requestId,
        uint256[] memory randomWords
    ) internal override {
        require(s_lotteryState == LotteryState.CALCULATING_WINNER, "Lottery is not calculating");
        require(s_requestIdToWinner[requestId] == address(0), "Request ID already processed");

        uint256 randomNumber = randomWords[0];
        uint256 indexOfWinner = randomNumber % s_players.length;
        address payable winner = s_players[indexOfWinner];
        
        (bool success, ) = winner.call{value: address(this).balance}("");
        require(success, "Transfer failed");

        s_lotteryState = LotteryState.OPEN;
        s_players = new address payable[](0);
        s_requestIdToWinner[requestId] = winner;

        emit WinnerPicked(winner);
    }

    modifier onlyOwner() {
        require(msg.sender == i_owner, "Only owner can call this"); 
        _;
    }
    
    function getPlayers() public view returns (address payable[] memory) {
        return s_players;
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    function getOwner() public view returns (address) {
        return i_owner;
    }
}