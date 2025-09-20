// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30; // 使用一个较新且稳定的版本

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

error HeartLink__NotOwner();
error HeartLink__RecipientNotFound();
error HeartLink__NotEnoughFunds();
error HeartLink__TransferFailed();
error HeartLink__RecipientAlreadyExists();
error HeartLink__AlreadyApplied();
error HeartLink__ApplicationNotFound();
error HeartLink__ApplicationNotPending();

/**
 * @title A Multi-Recipient Charity Donation Contract
 * @author Your Name
 * @notice This contract facilitates donations to multiple charitable recipients.
 * @dev Implements Chainlink price feeds for value conversion.
 */
contract HeartLink {
    // Type Declarations
    using PriceConverter for uint256;

    // State variables
    uint256 public constant MINIMUM_USD = 0;
    address private immutable i_owner;

    // --- New State Variables for Multi-Recipient Logic ---

    // Struct to hold information about each donation
    struct Donation {
        address funder;
        uint256 amount;
        string words;
        uint256 timestamp; // 新增：添加时间戳，让信息更完整
    }

    // Struct to hold recipient information
    struct RecipientInfo {
        address recipientAddress;
        string reason; // 接受捐赠的理由
        string topic; // 申请主题/类别
        string ipfsCID; // IPFS上传后的CID
        uint256 appliedTimestamp; // 申请时间
        bool isApproved; // 是否已批准
    }

    // Mapping from recipient address to their total balance
    mapping(address => uint256) private s_recipientToBalance;

    // Mapping from recipient address to an array of their donations
    mapping(address => Donation[]) private s_recipientToDonations;

    // Array to store all recipient addresses, allows for iteration
    address[] private s_recipients;

    // Mapping to quickly check if an address is a valid recipient
    mapping(address => bool) private s_isRecipient;

    // Array to store all recipient applications (both pending and approved)
    RecipientInfo[] private s_recipientApplications;

    // Mapping from recipient address to their application info
    mapping(address => RecipientInfo) private s_recipientInfo;

    // Mapping to check if someone has already applied
    mapping(address => bool) private s_hasApplied;

    AggregatorV3Interface private s_priceFeed;

    // --- Events ---
    event RecipientApplicationSubmitted(address indexed applicant, string reason, string topic, string ipfsCID);
    event RecipientApproved(address indexed recipient);
    event RecipientRejected(address indexed recipient);
    event DonationReceived(
        address indexed funder,
        address indexed recipient,
        uint256 amount,
        string words
    );
    event Withdrew(address indexed recipient, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != i_owner) revert HeartLink__NotOwner();
        _;
    }

    constructor(address priceFeed) {
        s_priceFeed = AggregatorV3Interface(priceFeed);
        i_owner = msg.sender;
    }

    /**
     * @notice Allows anyone to apply to become a recipient.
     * @param reason The reason for requesting donations.
     * @param topic The topic/category of the application.
     * @param ipfsCID The IPFS CID containing supporting documents.
     */
    function applyAsRecipient(string memory reason, string memory topic, string memory ipfsCID) public {
        if (s_hasApplied[msg.sender]) {
            revert HeartLink__AlreadyApplied();
        }
        
        RecipientInfo memory newApplication = RecipientInfo({
            recipientAddress: msg.sender,
            reason: reason,
            topic: topic,
            ipfsCID: ipfsCID,
            appliedTimestamp: block.timestamp,
            isApproved: false
        });
        
        s_isRecipient[msg.sender] = false;
        s_recipientApplications.push(newApplication);
        s_recipientInfo[msg.sender] = newApplication;
        s_hasApplied[msg.sender] = true;
        
        emit RecipientApplicationSubmitted(msg.sender, reason, topic, ipfsCID);
    }

    /**
     * @notice Approves a recipient application.
     * @param applicantAddress The address of the applicant to approve.
     * @dev Only the contract owner can call this function.
     */
    function approveRecipient(address applicantAddress) public onlyOwner {
        if (!s_hasApplied[applicantAddress]) {
            revert HeartLink__ApplicationNotFound();
        }
        if (s_isRecipient[applicantAddress]) {
            revert HeartLink__RecipientAlreadyExists();
        }
        
        // Update the application status
        s_recipientInfo[applicantAddress].isApproved = true;
        
        // Add to recipients
        s_recipients.push(applicantAddress);
        s_isRecipient[applicantAddress] = true;
        
        // Update the application in the array
        for (uint i = 0; i < s_recipientApplications.length; i++) {
            if (s_recipientApplications[i].recipientAddress == applicantAddress) {
                s_recipientApplications[i].isApproved = true;
                break;
            }
        }
        
        emit RecipientApproved(applicantAddress);
    }

    /**
     * @notice Rejects a recipient application.
     * @param applicantAddress The address of the applicant to reject.
     * @dev Only the contract owner can call this function.
     */
    function rejectRecipient(address applicantAddress) public onlyOwner {
        if (!s_hasApplied[applicantAddress]) {
            revert HeartLink__ApplicationNotFound();
        }
        if (s_isRecipient[applicantAddress]) {
            revert HeartLink__ApplicationNotPending();
        }
        
        // Remove from applications tracking
        delete s_recipientInfo[applicantAddress];
        s_hasApplied[applicantAddress] = false;
        
        // Remove from applications array
        for (uint i = 0; i < s_recipientApplications.length; i++) {
            if (s_recipientApplications[i].recipientAddress == applicantAddress) {
                // Move the last element to the current position and pop
                s_recipientApplications[i] = s_recipientApplications[s_recipientApplications.length - 1];
                s_recipientApplications.pop();
                break;
            }
        }
        
        emit RecipientRejected(applicantAddress);
    }

    /**
     * @notice Funds a specific recipient.
     * @param recipient The address of the recipient to fund.
     * @dev The sent ETH value must be at least MINIMUM_USD.
     */
    function fund(address recipient, string memory words) public payable {
        if (!s_isRecipient[recipient]) {
            revert HeartLink__RecipientNotFound();
        }
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "You need to spend more MON!"
        );

        s_recipientToBalance[recipient] += msg.value;
        s_recipientToDonations[recipient].push(
            Donation({
                funder: msg.sender,
                amount: msg.value,
                words: words,
                timestamp: block.timestamp // 记录捐赠时间
            })
        );

        emit DonationReceived(msg.sender, recipient, msg.value, words);
    }

    /**
     * @notice Allows a recipient to withdraw their funds.
     * @dev Can only be called by a valid recipient address.
     */
    function withdraw() public {
        if (!s_isRecipient[msg.sender]) {
            revert HeartLink__RecipientNotFound();
        }
        uint256 amountToWithdraw = s_recipientToBalance[msg.sender];
        if (amountToWithdraw <= 0) {
            revert HeartLink__NotEnoughFunds();
        }

        s_recipientToBalance[msg.sender] = 0;

        (bool success, ) = payable(msg.sender).call{value: amountToWithdraw}("");
        if (!success) {
            // If the transfer fails, revert the state change.
            s_recipientToBalance[msg.sender] = amountToWithdraw;
            revert HeartLink__TransferFailed();
        }

        emit Withdrew(msg.sender, amountToWithdraw);
    }

    /*
     * =============================================================
     *                     Getter Functions
     * =============================================================
     */

    /**
     * @notice Gets the total balance for a specific recipient.
     * @param recipient The address of the recipient.
     * @return The total amount of ETH donated to them.
     */
    function getRecipientBalance(address recipient)
        public
        view
        returns (uint256)
    {
        return s_recipientToBalance[recipient];
    }

    function isRecipient(address recipient) public view returns (bool) {
        return s_isRecipient[recipient];
    }

    function hasFunderDonated(address recipient, address funder) public view returns (bool) {
        // 获取指定接受者的所有捐赠记录
        Donation[] memory donations = s_recipientToDonations[recipient];

        // 遍历捐赠数组
        for (uint i = 0; i < donations.length; i++) {
            // 如果找到匹配的捐赠者，立即返回 true
            if (donations[i].funder == funder) {
                return true;
            }
        }
        // 如果循环结束仍未找到，返回 false
        return false;
    }
    
    function getTotalDonatedByFunder(address recipient, address funder) public view returns (uint256) {
        uint256 totalAmount = 0;
        Donation[] memory donations = s_recipientToDonations[recipient];
        for (uint i = 0; i < donations.length; i++) {
            if (donations[i].funder == funder) {
                totalAmount += donations[i].amount;
            }
        }
        return totalAmount;
    }

    /**
     * @notice 获取某个捐赠者对特定接受者的所有捐赠记录。
     * @param recipient 接受者的地址。
     * @param funder 要查询的捐赠者地址。
     * @return Donation[] memory - 包含该捐赠者所有捐赠记录的数组。
     */
    function getAllDonationsFromFunder(address recipient, address funder) public view returns (Donation[] memory) {
        Donation[] memory allDonations = s_recipientToDonations[recipient];
        
        // 第一次遍历，计算需要返回的记录数量
        uint count = 0;
        for (uint i = 0; i < allDonations.length; i++) {
            if (allDonations[i].funder == funder) {
                count++;
            }
        }

        if (count == 0) {
            return new Donation[](0); // 如果没有记录，返回空数组
        }
        
        // 创建一个大小刚好的新数组
        Donation[] memory funderDonations = new Donation[](count);
        uint resultIndex = 0;
        
        // 第二次遍历，填充新数组
        for (uint i = 0; i < allDonations.length; i++) {
            if (allDonations[i].funder == funder) {
                funderDonations[resultIndex] = allDonations[i];
                resultIndex++;
            }
        }
        return funderDonations;
    }

    // --- 其他 Getter 函数 ---

    function getDonationsForRecipient(address recipient)
        public
        view
        returns (Donation[] memory)
    {
        return s_recipientToDonations[recipient];
    }

    function getAllRecipients() public view returns (address[] memory) {
        return s_recipients;
    }

    /**
     * @notice Gets all recipient applications (both pending and approved).
     * @return RecipientInfo[] memory - Array of all applications.
     */
    function getAllApplications() public view returns (RecipientInfo[] memory) {
        return s_recipientApplications;
    }

    /**
     * @notice Gets pending recipient applications.
     * @return RecipientInfo[] memory - Array of pending applications.
     */
    function getPendingApplications() public view returns (RecipientInfo[] memory) {
        uint pendingCount = 0;
        
        // First pass: count pending applications
        for (uint i = 0; i < s_recipientApplications.length; i++) {
            if (!s_recipientApplications[i].isApproved) {
                pendingCount++;
            }
        }
        
        if (pendingCount == 0) {
            return new RecipientInfo[](0);
        }
        
        // Second pass: populate the result array
        RecipientInfo[] memory pendingApplications = new RecipientInfo[](pendingCount);
        uint resultIndex = 0;
        
        for (uint i = 0; i < s_recipientApplications.length; i++) {
            if (!s_recipientApplications[i].isApproved) {
                pendingApplications[resultIndex] = s_recipientApplications[i];
                resultIndex++;
            }
        }
        
        return pendingApplications;
    }

    /**
     * @notice Gets recipient information by address.
     * @param recipientAddress The address to query.
     * @return RecipientInfo memory - The recipient information.
     */
    function getRecipientInfo(address recipientAddress) public view returns (RecipientInfo memory) {
        return s_recipientInfo[recipientAddress];
    }

    /**
     * @notice Checks if an address has applied to be a recipient.
     * @param applicantAddress The address to check.
     * @return bool - True if the address has applied.
     */
    function hasApplied(address applicantAddress) public view returns (bool) {
        return s_hasApplied[applicantAddress];
    }

    function getRecipientsSumToken(address recipient) public view returns (uint256) {
        uint256 sum = 0;
        Donation[] memory alldonation = getDonationsForRecipient(recipient);
        for (uint i=0;i<alldonation.length;i++){
            sum +=alldonation[i].amount;
        }
        return sum;
    }

    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    function getOwner() public view returns (address) {
        return i_owner;
    }

    function getPriceFeed() public view returns (AggregatorV3Interface) {
        return s_priceFeed;
    }
}