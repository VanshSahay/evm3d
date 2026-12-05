// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Dungeon} from "../src/Dungeon.sol";

contract DungeonTest is Test {
    Dungeon d = new Dungeon();

    function test_frameShape() public view {
        (,,,, bytes memory f) = d.frames(8 * 65536, 8 * 65536, 0, 0, 0, 1, 80, 24);
        assertEq(f.length, 80 * 48);
        assertTrue(uint8(f[40]) >> 4 == 0 || uint8(f[40]) >> 4 == 7);
        assertEq(uint8(f[24 * 80 + 40]) >> 4, 5);
        assertGe(uint8(f[47 * 80 + 40]) >> 4, 1);
        assertLe(uint8(f[47 * 80 + 40]) >> 4, 2);
        for (uint256 i; i < f.length; i++) {
            assertGe(uint8(f[i]) & 15, 1);
            assertLe(uint8(f[i]) >> 4, 7);
        }
    }

    function test_cannotWalkThroughWall() public view {
        int256 x = 8 * 65536;
        int256 z = 8 * 65536;
        uint256 yaw;
        int256 pitch;
        for (uint256 i; i < 40; i++) (x, z, yaw, pitch,) = d.frames(x, z, yaw, pitch, 1, 1, 80, 24);
        assertLt(x, 10 * 65536 - 19661);
        assertGt(x, 9 * 65536);
    }

    function test_turnAndPitchClamp() public view {
        (,, uint256 yaw,,) = d.frames(8 * 65536, 8 * 65536, 0, 0, 5, 1, 80, 24);
        assertEq(yaw, 16384 - 130);
        int256 pitch;
        for (uint256 i; i < 100; i++) (,,, pitch,) = d.frames(8 * 65536, 8 * 65536, 0, pitch, 7, 1, 80, 24);
        assertEq(pitch, 68608);
    }

    function test_batchEqualsSingles() public view {
        (int256 x, int256 z, uint256 yaw, int256 p, bytes memory all) = d.frames(8 * 65536, 8 * 65536, 0, 0, 6, 3, 80, 24);
        int256 sx = 8 * 65536;
        int256 sz = 8 * 65536;
        uint256 sy;
        int256 sp;
        bytes memory last;
        for (uint256 i; i < 3; i++) (sx, sz, sy, sp, last) = d.frames(sx, sz, sy, sp, 6, 1, 80, 24);
        assertEq(all.length, 3 * 80 * 48);
        assertEq(yaw, sy);
        assertEq(x, sx);
        assertEq(z, sz);
        assertEq(p, sp);
        assertEq(keccak256(abi.encodePacked(_tail(all, 80 * 48))), keccak256(last));
    }

    function _tail(bytes memory b, uint256 len) internal pure returns (bytes memory r) {
        r = new bytes(len);
        for (uint256 i; i < len; i++) r[i] = b[b.length - len + i];
    }
}
