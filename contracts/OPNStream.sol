// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title OPNStream
 * @notice Real-time payment streaming protocol for OPN Chain
 * @dev Streams native OPN tokens per-second from sender to recipient
 * @author wija_ — IOPn Builders Growth Programme, Season 1
 */
contract OPNStream {

    // ─────────────────────────────────────────────
    //  STRUCTS
    // ─────────────────────────────────────────────

    struct Stream {
        address payable sender;
        address payable recipient;
        uint256 deposit;         // total OPN locked (wei)
        uint256 ratePerSecond;   // deposit / duration
        uint256 startTime;
        uint256 endTime;
        uint256 withdrawn;       // total already withdrawn by recipient
        bool    cancelled;
        bool    exists;
    }

    // ─────────────────────────────────────────────
    //  STATE
    // ─────────────────────────────────────────────

    uint256 public nextStreamId = 1;

    mapping(uint256 => Stream)      public streams;
    mapping(address => uint256[])   public senderStreams;
    mapping(address => uint256[])   public recipientStreams;

    // ─────────────────────────────────────────────
    //  EVENTS
    // ─────────────────────────────────────────────

    event StreamCreated(
        uint256 indexed streamId,
        address indexed sender,
        address indexed recipient,
        uint256 deposit,
        uint256 startTime,
        uint256 endTime
    );

    event Withdrawn(
        uint256 indexed streamId,
        address indexed recipient,
        uint256 amount
    );

    event StreamCancelled(
        uint256 indexed streamId,
        uint256 senderRefund,
        uint256 recipientAmount
    );

    // ─────────────────────────────────────────────
    //  WRITE
    // ─────────────────────────────────────────────

    /**
     * @notice Create a new payment stream
     * @param recipient Address that will receive streamed tokens
     * @param duration  Stream length in seconds (minimum 60)
     * @return streamId Unique identifier for the stream
     */
    function createStream(
        address payable recipient,
        uint256 duration
    ) external payable returns (uint256 streamId) {
        require(msg.value > 0,                          "OPNStream: deposit required");
        require(recipient != address(0),                "OPNStream: zero address");
        require(recipient != msg.sender,                "OPNStream: self-stream");
        require(duration >= 60,                         "OPNStream: min 60 seconds");
        require(msg.value >= duration,                  "OPNStream: deposit too small");

        streamId = nextStreamId++;

        uint256 ratePerSecond = msg.value / duration;
        // Refund dust (remainder from integer division)
        uint256 dust = msg.value - (ratePerSecond * duration);

        streams[streamId] = Stream({
            sender:        payable(msg.sender),
            recipient:     recipient,
            deposit:       msg.value - dust,
            ratePerSecond: ratePerSecond,
            startTime:     block.timestamp,
            endTime:       block.timestamp + duration,
            withdrawn:     0,
            cancelled:     false,
            exists:        true
        });

        senderStreams[msg.sender].push(streamId);
        recipientStreams[recipient].push(streamId);

        // Return dust to sender
        if (dust > 0) {
            payable(msg.sender).transfer(dust);
        }

        emit StreamCreated(streamId, msg.sender, recipient, msg.value - dust, block.timestamp, block.timestamp + duration);
    }

    /**
     * @notice Withdraw accrued tokens from a stream (recipient only)
     */
    function withdraw(uint256 streamId) external {
        Stream storage s = streams[streamId];
        require(s.exists,                   "OPNStream: not found");
        require(msg.sender == s.recipient,  "OPNStream: not recipient");
        require(!s.cancelled,               "OPNStream: cancelled");

        uint256 amount = _withdrawable(s);
        require(amount > 0,                 "OPNStream: nothing to withdraw");

        s.withdrawn += amount;
        s.recipient.transfer(amount);

        emit Withdrawn(streamId, msg.sender, amount);
    }

    /**
     * @notice Cancel an active stream (sender only).
     *         Recipient receives tokens streamed so far; sender gets the rest.
     */
    function cancel(uint256 streamId) external {
        Stream storage s = streams[streamId];
        require(s.exists,                   "OPNStream: not found");
        require(msg.sender == s.sender,     "OPNStream: not sender");
        require(!s.cancelled,               "OPNStream: already cancelled");
        require(block.timestamp < s.endTime,"OPNStream: stream ended");

        uint256 recipientAmount = _withdrawable(s);
        uint256 senderRefund    = s.deposit - s.withdrawn - recipientAmount;

        s.cancelled = true;

        if (recipientAmount > 0) s.recipient.transfer(recipientAmount);
        if (senderRefund    > 0) s.sender.transfer(senderRefund);

        emit StreamCancelled(streamId, senderRefund, recipientAmount);
    }

    // ─────────────────────────────────────────────
    //  READ
    // ─────────────────────────────────────────────

    function getStreamedAmount(uint256 streamId) external view returns (uint256) {
        Stream storage s = streams[streamId];
        require(s.exists, "OPNStream: not found");
        return _streamed(s);
    }

    function getWithdrawableAmount(uint256 streamId) external view returns (uint256) {
        Stream storage s = streams[streamId];
        require(s.exists, "OPNStream: not found");
        if (s.cancelled) return 0;
        return _withdrawable(s);
    }

    function getSenderStreams(address sender) external view returns (uint256[] memory) {
        return senderStreams[sender];
    }

    function getRecipientStreams(address recipient) external view returns (uint256[] memory) {
        return recipientStreams[recipient];
    }

    function getStream(uint256 streamId) external view returns (Stream memory) {
        require(streams[streamId].exists, "OPNStream: not found");
        return streams[streamId];
    }

    // ─────────────────────────────────────────────
    //  INTERNAL
    // ─────────────────────────────────────────────

    function _streamed(Stream storage s) internal view returns (uint256) {
        if (block.timestamp >= s.endTime) {
            return s.deposit;
        }
        uint256 elapsed = block.timestamp - s.startTime;
        return elapsed * s.ratePerSecond;
    }

    function _withdrawable(Stream storage s) internal view returns (uint256) {
        return _streamed(s) - s.withdrawn;
    }
}
