-- =========================================================
-- MODULAR SOLDIERS: POSE EDITS
-- Written by the pose editor, in QM Engine or in the soldier viewer. Applied over
-- script_poses.lua, in the viewer and in game: the joints as they stand here, and in
-- `more` what else differs from script_poses.lua (hands, layers, things he holds).
-- =========================================================
soldierPoseEdits = {
    ["attack1@infiltrator"] = {
        helmet = { -7.3, -1.9, -35.8 }, body = { angle = -43.3 },
        left = { elbow = { -22, 12 }, hand = { -16.5, 20.5 } },
        right = { elbow = { 13, -23 }, hand = { 27.5, -10.5 }, handAngle = -137 },
    },
    ["attack2@infiltrator"] = {
        helmet = { -5.7, -4.5, -16 }, body = { angle = -17 },
        left = { elbow = { -22, 12 }, hand = { -16.5, 20.5 } },
        right = { elbow = { 22.5, -5 }, hand = { 14, 14.5 }, handAngle = -70 },
    },
    ["attack3@infiltrator"] = {
        helmet = { -14.5, -5.6, -3.5 }, body = { angle = 19 },
        left = { elbow = { -35, -13 }, hand = { -37, -5 } },
        right = { elbow = { 5.5, 10.5 }, hand = { -27, 7.5 }, handAngle = 20, shoulder = { 6, -13.5 } },
    },
    ["idle"] = {
        helmet = { 4.3, -0.4, -3.5 }, body = { angle = 0 },
        left = { elbow = { -23, -6 }, foreFrom = { -24, -3.5 }, hand = { -11, 9 } },
        right = { elbow = { 24, -6.5 }, foreFrom = { 23.5, -3.5 }, hand = { 12.5, 21 } },
    },
    ["pinned"] = {
        helmet = { -1.5, 42 }, body = { angle = 0 },
        left = { elbow = { -18, 36 }, hand = { -8, 42 } },
        right = { elbow = { 26.5, 31.5 }, hand = { 15.5, 46.5 }, shoulder = { 17.5, 32.5 } },
        legs = {
            left = { foot = { -6, -33 }, footAngle = 100, hip = { -13, -6 }, knee = { -29, -26 }, toe = -1 },
            right = { foot = { 12.5, -46 }, hip = { 10, -5 }, knee = { 10.5, -28 } },
        },
    },
    ["reload2"] = {
        helmet = { -7.3, -1.8, -31.5 }, body = { angle = -43 },
        left = { elbow = { -5, 14 }, foreFrom = { -3, 15 }, hand = { 22, 22.5 }, handAngle = -90 },
        right = { elbow = { 19, -11.5 }, hand = { 25, 3 } },
    },
    ["reload4"] = {
        helmet = { -7.2, -1.8, -34 }, body = { angle = -43.9 },
        left = { elbow = { -21, 3.5 }, hand = { 2.5, 10 }, handAngle = 15, shoulder = { -20, 1 } },
        right = { elbow = { 19, -11.5 }, hand = { 25, 3 } },
    },
    ["reload5"] = {
        helmet = { -1.3, -3.9, -39.3 }, body = { angle = -43.3 },
        left = { elbow = { -5, 16 }, foreFrom = { -3, 17 }, hand = { 12.5, 21 }, handAngle = -90 },
        right = { elbow = { 24, -16 }, hand = { 26, 3 } },
    },
    ["reload7"] = {
        helmet = { -1.3, -3.8, -33.4 }, body = { angle = -43.9 },
        left = { elbow = { -8, 13 }, hand = { 14, 22 }, handAngle = -40, shoulder = { -17, -0.5 } },
        right = { elbow = { 24, -16 }, hand = { 26, 3 } },
    },
    ["reload8"] = {
        helmet = { 0.6, -2.2, -30.9 }, body = { angle = -43.6 },
        left = { elbow = { -7, 15 }, hand = { 11.5, 21.5 } },
        right = { elbow = { 21.5, -14 }, hand = { 18.3, 1.5 } },
    },
}
return soldierPoseEdits
