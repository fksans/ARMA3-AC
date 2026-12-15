#include "..\script_component.hpp"
/*
 * 预案存档：打包 / 解包、读任务自带的预案、自动保存。
 *
 * 存档是一个字符串（str 写出、parseSimpleArray 读回）：
 *   [格式版本 PLAN_FORMAT, [步, ...]]，步 = [[[id, 类型, 颜色, 数据], ...], 视角, 是否用镜头, 动作]
 *   元素只存前 4 项，t0 / t1 / 缓存在解包时重建（缓存是派生数据，占一大半体积）。
 *   id（plan_N）原样保留：后面步骤的动作按 id 指向前面的元素。
 * 我的存档：profileNamespace BRF_savedPlans = [[名字, 存档], ...]
 * 自动保存：profileNamespace BRF_planAuto = 存档
 * 任务自带：Eden 场景属性 BRF_missionPlans = str [[名字, 存档], ...]（见 BRF_fnc_edenPlans）
 *
 * Arguments:
 * 0: 操作 <STRING>
 *    "pack"：把 BRF_plan 打包，返回存档字符串
 *    "unpack" 存档：返回 [步, 最大的 plan_ 序号]，数据不对时返回 []
 *    "mission"：返回任务自带的预案 [[名字, 存档], ...]
 *    "autosave"：预案有内容时写入自动保存并存盘
 * 1: 参数
 *
 * Return Value:
 * 见各操作
 */

params [["_action", "", [""]], ["_arg", ""]];

private _fnc_hasContent = {
    BRF_plan findIf {(_x select 0) isNotEqualTo [] || {(_x param [3, []]) isNotEqualTo []}} >= 0
};

switch (_action) do {
    case "pack": {
        str [PLAN_FORMAT, BRF_plan apply {
            _x params ["_records", "_view", "_useView", ["_actions", []]];
            [_records apply {_x select [0, 4]}, _view, _useView, _actions]
        }]
    };

    case "unpack": {
        private _root = [];
        if (_arg isEqualType "" && {_arg select [0, 1] == "["}) then {
            _root = parseSimpleArray _arg;
        };
        private _result = [];
        if (_root isEqualTypeArray [0, []] && {(_root select 0) == PLAN_FORMAT}) then {
            private _maxSeq = 0;
            private _steps = [];
            private _seen = createHashMap;
            {
                if (_x isEqualType []) then {
                    _x params [["_records", [], [[]]], ["_view", [], [[]]], ["_useView", true, [true]], ["_actions", [], [[]]]];
                    if !(_view isEqualTypeArray [0, 0, 0]) then {_view = []};
                    private _out = [];
                    {
                        if (_x isEqualType []) then {
                            _x params [["_id", "", [""]], ["_type", "", [""]], ["_color", 0, [0]], ["_data", [], [[]]]];
                            // 缓存同时校验数据格式，不合法（或者是以后版本才有的类型）的元素丢掉
                            private _cache = [_type, _data] call BRF_fnc_buildCache;
                            if (_id select [0, 5] == "plan_" && {_cache isNotEqualTo []}) then {
                                if (_color < 0 || {_color >= count BRF_palette}) then {_color = 0};
                                _maxSeq = _maxSeq max (parseNumber (_id select [5]));
                                _out pushBack [_id, _type, floor _color, _data, -1e6, -1, _cache];
                            };
                        };
                    } forEach _records;
                    // 只保留指向更早步骤里确实存在的元素的动作；旧存档里的孤立动作直接丢掉
                    _actions = _actions select {_x isEqualTypeArray ["", ""] && {(_x select 0) in ["destroy", "remove"]} && {(_x select 1) in _seen}};
                    {_seen set [_x select E_ID, true]} forEach _out;
                    _steps pushBack [_out, _view, _useView, _actions];
                };
            } forEach (_root select 1);
            if (_steps isNotEqualTo []) then {_result = [_steps, _maxSeq]};
        };
        _result
    };

    case "mission": {
        // 先读场景属性；读不到时用属性 expression 在服务器上设的公共变量（两条路见 DESIGN.md「实现说明」）
        private _raw = getMissionConfigValue ["BRF_missionPlans", ""];
        private _source = "config";
        if !(_raw isEqualType "" && {_raw != ""}) then {
            _raw = missionNamespace getVariable ["BRF_missionPlans", ""];
            _source = ["none", "variable"] select (_raw isEqualType "" && {_raw != ""});
        };
        private _list = [];
        if (_raw isEqualType "" && {_raw select [0, 1] == "["}) then {
            _list = (parseSimpleArray _raw) select {_x isEqualTypeArray ["", ""]};
        };
        if (isNil "BRF_missionPlansLogged") then {
            BRF_missionPlansLogged = true;
            diag_log text format ["[BRF] mission plans: %1 (source: %2)", count _list, _source];
        };
        _list
    };

    case "autosave": {
        if (call _fnc_hasContent) then {
            profileNamespace setVariable ["BRF_planAuto", ["pack"] call BRF_fnc_planStore];
            saveProfileNamespace;
        };
    };
};
