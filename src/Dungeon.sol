// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// A raycasting dungeon crawler as a pure function, meant for eth_call.
contract Dungeon {
    // one bit per tile at z*16+x
    uint256 constant MAP = 0xffff800180018001800180e1840184018401800180e18001800180018001ffff;
    // Q15 sine table, 1024 entries
    bytes constant SIN = hex"000000c90192025b032403ed04b6057f0648071107d908a2096a0a330afb0bc40c8c0d540e1c0ee30fab1072113a120112c8138f1455151c15e216a8176e183318f919be1a821b471c0b1ccf1d931e571f1a1fdd209f2161222322e523a62467252825e826a82767282628e529a32a612b1f2bdc2c992d552e112ecc2f87304130fb31b5326e332633df3496354d360436ba376f382438d9398c3a403af23ba53c563d073db83e683f173fc54073412141ce427a432543d0447a452445cd4675471c47c34869490f49b44a584afb4b9d4c3f4ce04d814e204ebf4f5d4ffb5097513351ce52685302539b543254c9556055f5568a571d57b0584258d3596459f35a825b0f5b9c5c285cb35d3e5dc75e4f5ed75f5d5fe3606860eb616e61f0627162f1637063ee646c64e8656365dd665666cf674667bc683268a66919698b69fd6a6d6adc6b4a6bb76c236c8e6cf86d616dc96e306e966efb6f5e6fc17022708370e27140719d71f9725472ae7307735e73b5740a745f74b27504755575a575f37641768d76d87722776b77b377fa783f788478c77909794a798979c87a057a417a7c7ab67aee7b267b5c7b917bc57bf87c297c597c887cb67ce37d0e7d397d627d897db07dd57dfa7e1d7e3e7e5f7e7e7e9c7eb97ed57eef7f097f217f377f4d7f617f747f867f977fa67fb47fc17fcd7fd87fe17fe97ff07ff57ff97ffd7ffe7fff7ffe7ffd7ff97ff57ff07fe97fe17fd87fcd7fc17fb47fa67f977f867f747f617f4d7f377f217f097eef7ed57eb97e9c7e7e7e5f7e3e7e1d7dfa7dd57db07d897d627d397d0e7ce37cb67c887c597c297bf87bc57b917b5c7b267aee7ab67a7c7a417a0579c87989794a790978c77884783f77fa77b3776b772276d8768d764175f375a57555750474b2745f740a73b5735e730772ae725471f9719d714070e2708370226fc16f5e6efb6e966e306dc96d616cf86c8e6c236bb76b4a6adc6a6d69fd698b691968a6683267bc674666cf665665dd656364e8646c63ee637062f1627161f0616e60eb60685fe35f5d5ed75e4f5dc75d3e5cb35c285b9c5b0f5a8259f3596458d3584257b0571d568a55f5556054c95432539b5302526851ce513350974ffb4f5d4ebf4e204d814ce04c3f4b9d4afb4a5849b4490f486947c3471c467545cd4524447a43d04325427a41ce412140733fc53f173e683db83d073c563ba53af23a40398c38d93824376f36ba3604354d349633df3326326e31b530fb30412f872ecc2e112d552c992bdc2b1f2a6129a328e52826276726a825e82528246723a622e522232161209f1fdd1f1a1e571d931ccf1c0b1b471a8219be18f91833176e16a815e2151c1455138f12c81201113a10720fab0ee30e1c0d540c8c0bc40afb0a33096a08a207d907110648057f04b603ed0324025b019200c90000ff37fe6efda5fcdcfc13fb4afa81f9b8f8eff827f75ef696f5cdf505f43cf374f2acf1e4f11df055ef8eeec6edffed38ec71ebabeae4ea1ee958e892e7cde707e642e57ee4b9e3f5e331e26de1a9e0e6e023df61de9fdddddd1bdc5adb99dad8da18d958d899d7dad71bd65dd59fd4e1d424d367d2abd1efd134d079cfbfcf05ce4bcd92ccdacc21cb6acab3c9fcc946c891c7dcc727c674c5c0c50ec45bc3aac2f9c248c198c0e9c03bbf8dbedfbe32bd86bcdbbc30bb86badcba33b98bb8e4b83db797b6f1b64cb5a8b505b463b3c1b320b27fb1e0b141b0a3b005af69aecdae32ad98acfeac65abceab37aaa0aa0ba976a8e3a850a7bea72da69ca60da57ea4f1a464a3d8a34da2c2a239a1b1a129a0a3a01d9f989f159e929e109d8f9d0f9c909c129b949b189a9d9a2399aa993198ba984497ce975a96e7967596039593952494b6944993dd93729308929f923791d0916a910590a2903f8fde8f7d8f1e8ec08e638e078dac8d528cf98ca28c4b8bf68ba18b4e8afc8aab8a5b8a0d89bf8973892888de8895884d880687c1877c873986f786b68677863885fb85bf8584854a851284da84a4846f843b840883d783a78378834a831d82f282c7829e82778250822b820681e381c281a1818281648147812b811180f780df80c980b3809f808c807a8069805a804c803f80338028801f80178010800b8007800380028001800280038007800b80108017801f80288033803f804c805a8069807a808c809f80b380c980df80f78111812b81478164818281a181c281e38206822b82508277829e82c782f2831d834a837883a783d78408843b846f84a484da8512854a858485bf85fb8638867786b686f78739877c87c18806884d889588de8928897389bf8a0d8a5b8aab8afc8b4e8ba18bf68c4b8ca28cf98d528dac8e078e638ec08f1e8f7d8fde903f90a29105916a91d09237929f9308937293dd944994b6952495939603967596e7975a97ce984498ba993199aa9a239a9d9b189b949c129c909d0f9d8f9e109e929f159f98a01da0a3a129a1b1a239a2c2a34da3d8a464a4f1a57ea60da69ca72da7bea850a8e3a976aa0baaa0ab37abceac65acfead98ae32aecdaf69b005b0a3b141b1e0b27fb320b3c1b463b505b5a8b64cb6f1b797b83db8e4b98bba33badcbb86bc30bcdbbd86be32bedfbf8dc03bc0e9c198c248c2f9c3aac45bc50ec5c0c674c727c7dcc891c946c9fccab3cb6acc21ccdacd92ce4bcf05cfbfd079d134d1efd2abd367d424d4e1d59fd65dd71bd7dad899d958da18dad8db99dc5add1bddddde9fdf61e023e0e6e1a9e26de331e3f5e4b9e57ee642e707e7cde892e958ea1eeae4ebabec71ed38edffeec6ef8ef055f11df1e4f2acf374f43cf505f5cdf696f75ef827f8eff9b8fa81fb4afc13fcdcfda5fe6eff37";

    // 16384 angle units per turn, positions and pitch in Q16.16
    uint256 constant TURN = 16384;
    int256 constant ONE = 65536;
    int256 constant MOVE = 6554; // 0.1
    int256 constant RADIUS = 19661; // 0.3
    int256 constant MAX_PITCH = 68608; // pi/3

    /// @param key 0 none, 1-4 WASD, 5/6 turn left/right, 7/8 pitch up/down
    function frames(int256 x, int256 z, uint256 yaw, int256 pitch, uint8 key, uint256 n, uint256 w, uint256 h)
        external
        pure
        returns (int256, int256, uint256, int256, bytes memory all)
    {
        bytes memory t = SIN;
        for (uint256 i; i < n; i++) {
            (x, z, yaw, pitch) = _step(t, x, z, yaw, pitch, key);
            all = bytes.concat(all, _render(t, x, z, yaw, pitch, w, h));
        }
        return (x, z, yaw, pitch, all);
    }

    function _step(bytes memory t, int256 x, int256 z, uint256 yaw, int256 pitch, uint8 key)
        private
        pure
        returns (int256, int256, uint256, int256)
    {
        if (key >= 1 && key <= 4) {
            uint256 a = key == 1 ? yaw : key == 2 ? yaw + TURN / 2 : key == 3 ? yaw + TURN * 3 / 4 : yaw + TURN / 4;
            int256 nx = x + (_sin(t, a + TURN / 4) * MOVE) / 32768;
            int256 nz = z + (_sin(t, a) * MOVE) / 32768;
            if (_canMove(nx, nz)) (x, z) = (nx, nz);
        } else if (key == 5) {
            yaw = (yaw + TURN - 130) % TURN;
        } else if (key == 6) {
            yaw = (yaw + 130) % TURN;
        } else if (key == 7) {
            pitch = pitch + 1966 > MAX_PITCH ? MAX_PITCH : pitch + 1966;
        } else if (key == 8) {
            pitch = pitch - 1966 < -MAX_PITCH ? -MAX_PITCH : pitch - 1966;
        }
        return (x, z, yaw, pitch);
    }

    struct Cam {
        int256 px;
        int256 pz;
        uint256 yaw;
        int256 horizon;
        int256 w;
        int256 rows;
        int256[] dist; // per row offset from the horizon
        int256[] fog;
    }

    struct Hit {
        int256 d;
        int256 u; // along the hit face, Q16
        bool ns;
        bool pillar;
    }

    /// one byte per pixel, w x 2h: material << 4 | brightness 1..15
    /// materials: 0 ceiling, 1 floor, 2 floor groove, 3 brick, 4 mortar, 5 pillar, 6 pillar mortar, 7 ceiling groove
    function _render(bytes memory t, int256 px, int256 pz, uint256 yaw, int256 pitch, uint256 w, uint256 h)
        private
        pure
        returns (bytes memory out)
    {
        int256 rows = int256(2 * h);
        int256 wi = int256(w);
        uint256 n = uint256(rows + wi) + 8;
        Cam memory k = Cam(px, pz, yaw, rows / 2 + (pitch * wi) / (2 * ONE), wi, rows, new int256[](n), new int256[](n));
        for (uint256 i; i < n; i++) {
            int256 d = ((wi * ONE) / 4 * ONE) / (int256(i) * ONE + ONE / 2);
            k.dist[i] = d;
            k.fog[i] = _fog(d);
        }
        out = new bytes(w * 2 * h);
        for (uint256 c; c < w; c++) _column(t, k, out, c);
    }

    function _column(bytes memory t, Cam memory k, bytes memory out, uint256 c) private pure {
        unchecked {
            // planar camera, 90 degree fov: ray = forward + right * x
            int256 camX = (int256((2 * c + 1) * 32768) / k.w) - 32768;
            int256 fx = _sin(t, k.yaw + TURN / 4);
            int256 fz = _sin(t, k.yaw);
            int256 dx = fx - (fz * camX) / 32768;
            int256 dz = fz + (fx * camX) / 32768;

            Hit memory hit = _cast(k.px, k.pz, dx, dz);
            int256 perp = hit.d < MOVE ? MOVE : hit.d;
            int256 lineQ = (k.w * ONE * ONE) / (2 * perp);
            int256 topQ = k.horizon * ONE - lineQ / 2;
            int256 botQ = topQ + lineQ;

            int256 yTop = _rows(topQ, k.rows);
            int256 yBot = _rows(botQ, k.rows);

            _flat(k, out, c, 0, yTop, dx, dz, true);
            _wall(k, out, c, yTop, yBot, hit, topQ, lineQ, _fog(perp) - (hit.ns ? int256(3) : int256(0)));
            _flat(k, out, c, yBot, k.rows, dx, dz, false);
        }
    }

    function _rows(int256 q, int256 rows) private pure returns (int256 r) {
        unchecked {
            int256 v = q - ONE / 2;
            r = v <= 0 ? int256(0) : (v + ONE - 1) / ONE;
            if (r > rows) r = rows;
        }
    }

    /// floor and ceiling in one loop, in Yul because it runs for most pixels
    function _flat(Cam memory k, bytes memory out, uint256 c, int256 y0, int256 y1, int256 dx, int256 dz, bool ceiling)
        private
        pure
    {
        assembly ("memory-safe") {
            let px := mload(k)
            let pz := mload(add(k, 32))
            let horizon := mload(add(k, 96))
            let stride := mload(add(k, 128))
            let distBase := add(mload(add(k, 192)), 32)
            let fogBase := add(mload(add(k, 224)), 32)
            let base := add(add(out, 32), c)
            let i0 := sub(0, horizon)
            let sgn := 1
            let fmat := 1
            let gmat := 2
            let bias := 0
            if ceiling {
                i0 := sub(horizon, 1)
                sgn := not(0)
                fmat := 0
                gmat := 7
                bias := not(2)
            }
            for { let y := y0 } slt(y, y1) { y := add(y, 1) } {
                let i := add(i0, mul(sgn, y))
                let along := mload(add(distBase, shl(5, i)))
                let wx := add(px, sar(15, mul(dx, along)))
                let wz := add(pz, sar(15, mul(dz, along)))
                let groove := or(lt(and(wx, 0x7fff), 2800), lt(and(wz, 0x7fff), 2800))
                let sh := add(mload(add(fogBase, shl(5, i))), bias)
                if iszero(groove) {
                    sh := add(sh, sub(and(add(mul(sar(15, wx), 7), mul(sar(15, wz), 13)), 3), 1))
                }
                if slt(sh, 1) { sh := 1 }
                if sgt(sh, 15) { sh := 15 }
                mstore8(add(base, mul(y, stride)), or(shl(4, add(fmat, mul(groove, sub(gmat, fmat)))), sh))
            }
        }
    }

    /// brick texture, also Yul
    function _wall(Cam memory k, bytes memory out, uint256 c, int256 y0, int256 y1, Hit memory hit, int256 topQ, int256 lineQ, int256 shade)
        private
        pure
    {
        uint256 stride = uint256(k.w);
        uint256 u = uint256(hit.u);
        uint256 matBase = hit.pillar ? 5 : 3;
        assembly ("memory-safe") {
            let base := add(add(out, 32), c)
            let u3 := mul(u, 3)
            for { let y := y0 } slt(y, y1) { y := add(y, 1) } {
                let v := sdiv(mul(sub(add(mul(y, 65536), 32768), topQ), 65536), lineQ)
                if slt(v, 0) { v := 0 }
                if sgt(v, 65535) { v := 65535 }
                v := mul(v, 6)
                let course := sar(16, v)
                let ux := add(u3, shl(15, and(course, 1)))
                let mortar := or(lt(and(v, 0xffff), 4500), lt(and(ux, 0xffff), 3000))
                let sh := shade
                if iszero(mortar) { sh := add(sh, sub(and(add(mul(course, 7), mul(shr(16, ux), 13)), 3), 1)) }
                if slt(sh, 1) { sh := 1 }
                if sgt(sh, 15) { sh := 15 }
                mstore8(add(base, mul(y, stride)), or(shl(4, add(matBase, mortar)), sh))
            }
        }
    }

    function _put(bytes memory out, uint256 idx, uint256 px) private pure {
        assembly ("memory-safe") {
            mstore8(add(add(out, 32), idx), px)
        }
    }

    function _fog(int256 dist) private pure returns (int256) {
        return _clamp(15 - (dist * 14) / (12 * ONE));
    }

    function _clamp(int256 s) private pure returns (int256) {
        return s < 1 ? int256(1) : s > 15 ? int256(15) : s;
    }

    // DDA
    function _cast(int256 px, int256 pz, int256 dx, int256 dz) private pure returns (Hit memory r) {
        unchecked {
            int256 mx = px >> 16;
            int256 mz = pz >> 16;
            int256 ddx = dx == 0 ? type(int128).max : (int256(1) << 31) / (dx < 0 ? -dx : dx);
            int256 ddz = dz == 0 ? type(int128).max : (int256(1) << 31) / (dz < 0 ? -dz : dz);
            int256 sx = dx == 0 ? type(int128).max : ((dx > 0 ? ((mx + 1) << 16) - px : px - (mx << 16)) * ddx) >> 16;
            int256 sz = dz == 0 ? type(int128).max : ((dz > 0 ? ((mz + 1) << 16) - pz : pz - (mz << 16)) * ddz) >> 16;
            while (true) {
                if (sx < sz) {
                    r.d = sx;
                    sx += ddx;
                    mx += dx > 0 ? int256(1) : -1;
                    r.ns = false;
                } else {
                    r.d = sz;
                    sz += ddz;
                    mz += dz > 0 ? int256(1) : -1;
                    r.ns = true;
                }
                if (r.d >= 20 * ONE || _cell(mx, mz)) break;
            }
            r.u = (r.ns ? px + (dx * r.d) / 32768 : pz + (dz * r.d) / 32768) & 0xffff;
            r.pillar = !(mx == 0 || mx == 15 || mz == 0 || mz == 15);
        }
    }

    function _canMove(int256 x, int256 z) private pure returns (bool) {
        return !_wall(x, z) && !_wall(x + RADIUS, z) && !_wall(x - RADIUS, z) && !_wall(x, z + RADIUS)
            && !_wall(x, z - RADIUS) && !_wall(x + RADIUS, z + RADIUS) && !_wall(x + RADIUS, z - RADIUS)
            && !_wall(x - RADIUS, z + RADIUS) && !_wall(x - RADIUS, z - RADIUS);
    }

    function _wall(int256 px, int256 pz) private pure returns (bool) {
        return _cell(px >> 16, pz >> 16);
    }

    function _cell(int256 x, int256 z) private pure returns (bool) {
        unchecked {
            if (x < 0 || x >= 16 || z < 0 || z >= 16) return true;
            return (MAP >> uint256(z * 16 + x)) & 1 == 1;
        }
    }

    function _sin(bytes memory t, uint256 a) private pure returns (int256 r) {
        assembly ("memory-safe") {
            r := signextend(1, shr(240, mload(add(add(t, 32), shl(1, and(shr(4, a), 1023))))))
        }
    }
}
