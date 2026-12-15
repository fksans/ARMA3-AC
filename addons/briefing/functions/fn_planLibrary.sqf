#include "..\script_component.hpp"
/*
 * 主持界面右侧的预案库（编排模式时显示）：任务自带的预案、我的存档、自动保存。
 * 行信息存在 BRF_planRows = [[来源, 名字, 存档], ...]，和列表的行一一对应；来源是 "mission" / "mine" / "auto"。
 * 存档格式见 BRF_fnc_planStore。
 *
 * Arguments:
 * 0: 操作 <STRING>
 *    "refresh"：重新列出 / "select" 行号：把名字填进输入框
 *    "save"：按输入框里的名字存进我的存档（重名 3 秒内再按一次覆盖）
 *    "load"：载入选中的预案（当前预案有内容时 3 秒内再按一次替换）
 *    "delete"：删除选中的存档（任务自带的不能删，3 秒内再按一次确认）
 * 1: 行号 <NUMBER>（select）
 */

params [["_action", "", [""]], ["_row", -1, [0]]];

private _display = uiNamespace getVariable ["BRF_presenter", displayNull];
if (isNull _display) exitWith {};
private _list = _display displayCtrl IDC_BRF_P_LIB_LIST;
private _nameCtrl = _display displayCtrl IDC_BRF_P_LIB_NAME;
private _now = diag_tickTime;

private _fnc_msg = {
    params ["_text", ["_color", [1, 0.85, 0.4, 1]]];
    [_text, _color] call BRF_fnc_presenterMessage;
};
private _fnc_confirm = {
    // 3 秒内对同一个对象按两次才执行
    params ["_tag", "_text"];
    BRF_libArmed params ["_armedTag", "_armedAt"];
    if (_armedTag != _tag || {_now - _armedAt > 3}) exitWith {
        BRF_libArmed = [_tag, _now];
        [_text, [1, 0.5, 0.4, 1]] call _fnc_msg;
        false
    };
    BRF_libArmed = ["", -10];
    true
};
private _fnc_saved = {
    (profileNamespace getVariable ["BRF_savedPlans", []]) select {_x isEqualTypeArray ["", ""]}
};
private _fnc_selected = {
    BRF_planRows param [lbCurSel _list, []]
};

if (isNil "BRF_libArmed") then {BRF_libArmed = ["", -10]};

switch (_action) do {
    case "refresh": {
        BRF_planRows = [];
        {
            BRF_planRows pushBack ["mission", _x select 0, _x select 1];
        } forEach (["mission"] call BRF_fnc_planStore);
        {
            BRF_planRows pushBack ["mine", _x select 0, _x select 1];
        } forEach (call _fnc_saved);
        private _auto = profileNamespace getVariable ["BRF_planAuto", ""];
        if (_auto isEqualType "" && {_auto != ""}) then {
            BRF_planRows pushBack ["auto", localize "STR_BRF_LibAutoName", _auto];
        };

        uiNamespace setVariable ["BRF_suppressLibSel", true];
        lbClear _list;
        {
            _x params ["_source", "_name"];
            private _tag = localize (switch (_source) do {
                case "mission": {"STR_BRF_LibTagMission"};
                case "mine": {"STR_BRF_LibTagMine"};
                default {"STR_BRF_LibTagAuto"};
            });
            private _index = _list lbAdd format ["%1  %2", _tag, _name];
            _list lbSetColor [_index, switch (_source) do {
                case "mission": {[1, 0.8, 0.45, 1]};
                case "mine": {[0.8, 0.95, 0.9, 1]};
                default {[0.6, 0.65, 0.65, 1]};
            }];
        } forEach BRF_planRows;
        if (BRF_planRows isEqualTo []) then {
            private _index = _list lbAdd localize "STR_BRF_LibEmpty";
            _list lbSetColor [_index, [0.6, 0.65, 0.65, 1]];
        };
        _list lbSetCurSel -1;
        uiNamespace setVariable ["BRF_suppressLibSel", false];
    };

    case "select": {
        private _entry = BRF_planRows param [_row, []];
        if (_entry isEqualTo [] || {(_entry select 0) == "auto"}) exitWith {};
        _nameCtrl ctrlSetText (_entry select 1);
    };

    case "save": {
        private _name = trim ctrlText _nameCtrl;
        if (_name == "") exitWith {
            [localize "STR_BRF_MsgLibNoName", [1, 0.5, 0.4, 1]] call _fnc_msg;
            ctrlSetFocus _nameCtrl;
        };
        if (BRF_plan findIf {(_x select 0) isNotEqualTo [] || {(_x param [3, []]) isNotEqualTo []}} < 0) exitWith {
            [localize "STR_BRF_MsgLibNothing", [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        private _saved = call _fnc_saved;
        private _index = _saved findIf {(_x select 0) == _name};
        if (_index >= 0 && {!(["save:" + _name, format [localize "STR_BRF_MsgLibOverwrite", _name]] call _fnc_confirm)}) exitWith {};
        private _entry = [_name, ["pack"] call BRF_fnc_planStore];
        if (_index >= 0) then {_saved set [_index, _entry]} else {_saved pushBack _entry};
        profileNamespace setVariable ["BRF_savedPlans", _saved];
        saveProfileNamespace;
        ["refresh"] call BRF_fnc_planLibrary;
        [format [localize "STR_BRF_MsgLibSaved", _name], [0.55, 1, 0.9, 1]] call _fnc_msg;
    };

    case "load": {
        private _entry = call _fnc_selected;
        if (_entry isEqualTo []) exitWith {
            [localize "STR_BRF_MsgLibPick", [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        _entry params ["_source", "_name", "_data"];
        // 播放到一半时换预案，已经播出去的元素就撤不回来了
        if (BRF_planPlayed isNotEqualTo []) exitWith {
            [localize "STR_BRF_MsgLibPlaying", [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        private _unpacked = ["unpack", _data] call BRF_fnc_planStore;
        if (_unpacked isEqualTo []) exitWith {
            [format [localize "STR_BRF_MsgLibBroken", _name], [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        private _hasContent = BRF_plan findIf {(_x select 0) isNotEqualTo [] || {(_x param [3, []]) isNotEqualTo []}} >= 0;
        if (_hasContent && {!(["load:" + _source + _name, format [localize "STR_BRF_MsgLibReplace", _name]] call _fnc_confirm)}) exitWith {};

        _unpacked params ["_steps", "_maxSeq"];
        BRF_plan = _steps;
        BRF_planEditStep = 0;
        BRF_planSeq = BRF_planSeq max _maxSeq;
        BRF_planLive = createHashMap;
        BRF_hoverId = "";
        if (_source != "auto") then {_nameCtrl ctrlSetText _name};
        // 编排视图跳到第一步的视角
        private _view = (_steps select 0) select 1;
        if (_view isNotEqualTo []) then {
            _view params ["_cx", "_cy", "_scale"];
            private _map = _display displayCtrl IDC_BRF_MAP;
            ctrlMapAnimClear _map;
            _map ctrlMapAnimAdd [0.4, _scale, [_cx, _cy]];
            ctrlMapAnimCommit _map;
        };
        [format [localize "STR_BRF_MsgLibLoaded", _name, count _steps], [0.55, 1, 0.9, 1]] call _fnc_msg;
    };

    case "delete": {
        private _entry = call _fnc_selected;
        if (_entry isEqualTo []) exitWith {
            [localize "STR_BRF_MsgLibPick", [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        _entry params ["_source", "_name"];
        if (_source == "mission") exitWith {
            [localize "STR_BRF_MsgLibMissionReadOnly", [1, 0.5, 0.4, 1]] call _fnc_msg;
        };
        if !(["delete:" + _source + _name, format [localize "STR_BRF_MsgLibDeleteConfirm", _name]] call _fnc_confirm) exitWith {};
        if (_source == "auto") then {
            profileNamespace setVariable ["BRF_planAuto", ""];
        } else {
            profileNamespace setVariable ["BRF_savedPlans", (call _fnc_saved) select {(_x select 0) != _name}];
        };
        saveProfileNamespace;
        ["refresh"] call BRF_fnc_planLibrary;
        [format [localize "STR_BRF_MsgLibDeleted", _name], [0.55, 1, 0.9, 1]] call _fnc_msg;
    };
};
