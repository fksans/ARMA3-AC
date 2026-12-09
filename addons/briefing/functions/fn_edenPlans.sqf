#include "..\script_component.hpp"
/*
 * Eden 场景属性「简报预案」的选择控件（Cfg3DEN >> Attributes >> BRF_PlanPicker，菜单「属性 → 简报预案」）。
 * 列出任务里已经带着的预案、本机的存档（profileNamespace BRF_savedPlans）和自动保存（BRF_planAuto），
 * 每个预案一个按钮，点一下勾选 / 取消；按确定后把勾选的写进场景属性 BRF_missionPlans = str [[名字, 存档], ...]
 * （存档格式见 BRF_fnc_planStore）。任务里的和存档里的同名但内容不同时分两行列出，由作者自己选。
 * 行信息存在 uiNamespace BRF_edenPlanRows = [[名字, 存档, 来源, 已勾选], ...]，来源是 "mission" / "mine" / "auto"。
 *
 * 不用列表框：0.5.0 实测在 Eden 属性窗口里，列表框不管写在 config 里还是用 ctrlCreate 创建（ctrlListbox、RscListBox 都试过），
 * 建出来都是静态文本（ctrlType 0），lbAdd 加不进去。按钮在 "load" 里用 ctrlCreate 创建，最多 EDEN_MAX_ROWS 个。
 * RPT 里写 [BRF] Eden plan ... 几行，排查用。
 *
 * Arguments:
 * 0: 操作 <STRING> "load"（attributeLoad）/ "save"（attributeSave）/ "toggle"（点了一个按钮）
 * 1: 控件 <CONTROL>：load 时是属性的控件组，toggle 时是按钮
 * 2: load：场景属性里存的值 <STRING>
 *
 * Return Value:
 * save：要存进场景属性的值 <STRING>（没勾选时为 ""，即默认值，不写进任务）
 */

#define EDEN_MAX_ROWS 10

params [["_action", "", [""]], ["_ctrl", controlNull, [controlNull]], ["_arg", ""]];

private _fnc_rowText = {
    params ["_name", "", "_source", "_picked"];
    format [
        "%1  %2  (%3)",
        ["[  ]", "[X]"] select _picked,
        _name,
        localize (switch (_source) do {
            case "mission": {"STR_BRF_EdenFromMission"};
            case "auto": {"STR_BRF_EdenFromAuto"};
            default {"STR_BRF_EdenFromProfile"};
        })
    ]
};
private _fnc_rowColor = {
    [[0.75, 0.75, 0.75, 1], [0.55, 1, 0.6, 1]] select (_this select 3)
};

switch (_action) do {
    case "load": {
        private _rows = [];
        if (_arg isEqualType "" && {_arg select [0, 1] == "["}) then {
            {
                _rows pushBack [_x select 0, _x select 1, "mission", true];
            } forEach ((parseSimpleArray _arg) select {_x isEqualTypeArray ["", ""]});
        };
        private _embedded = count _rows;
        private _fnc_add = {
            params ["_entry", "_source"];
            // 和任务里的一模一样就不重复列出
            if (_rows findIf {_x select [0, 2] isEqualTo _entry} < 0) then {
                _rows pushBack [_entry select 0, _entry select 1, _source, false];
            };
        };
        private _saved = (profileNamespace getVariable ["BRF_savedPlans", []]) select {_x isEqualTypeArray ["", ""]};
        {
            [_x, "mine"] call _fnc_add;
        } forEach _saved;
        // 自动保存也列出来：在预览里编排完没点保存，直接回 Eden 也能选
        private _auto = profileNamespace getVariable ["BRF_planAuto", ""];
        private _hasAuto = _auto isEqualType "" && {_auto != ""};
        if (_hasAuto) then {
            [[localize "STR_BRF_EdenAutoName", _auto], "auto"] call _fnc_add;
        };
        // 放不下的不显示；任务里已经带的排在前面，不会被挤掉
        if (count _rows > EDEN_MAX_ROWS) then {_rows resize EDEN_MAX_ROWS};
        uiNamespace setVariable ["BRF_edenPlanRows", _rows];

        // 坐标相对于属性的控件组：标题在左边 48 格，按钮占右边 82 格，每行 5 格高（和 Eden 自带属性对齐）
        private _display = ctrlParent _ctrl;
        private _gridW = pixelW * pixelGrid * 0.5;
        private _gridH = pixelH * pixelGrid * 0.5;
        private _types = [];
        {
            private _button = _display ctrlCreate ["ctrlButton", IDC_BRF_EDEN_ROW + _forEachIndex, _ctrl];
            _button ctrlSetPosition [48 * _gridW, _forEachIndex * 5 * _gridH, 82 * _gridW, 5 * _gridH];
            _button ctrlCommit 0;
            _button ctrlSetText (_x call _fnc_rowText);
            _button ctrlSetTextColor (_x call _fnc_rowColor);
            _button setVariable ["BRF_row", _forEachIndex];
            _button ctrlAddEventHandler ["ButtonClick", {
                params ["_button"];
                ["toggle", _button] call BRF_fnc_edenPlans;
            }];
            _types pushBack ctrlType _button;
        } forEach _rows;
        if (_rows isEqualTo []) then {
            private _hint = _display ctrlCreate ["ctrlStaticMulti", IDC_BRF_EDEN_ROW, _ctrl];
            _hint ctrlSetPosition [48 * _gridW, 0, 82 * _gridW, 3 * 5 * _gridH];
            _hint ctrlCommit 0;
            _hint ctrlSetText localize "STR_BRF_EdenEmpty";
            _hint ctrlSetTextColor [0.6, 0.6, 0.6, 1];
        };
        diag_log text format ["[BRF] Eden plan list: mission %1, saved %2, autosave %3, rows %4, control types %5", _embedded, count _saved, _hasAuto, count _rows, _types];
    };
    case "toggle": {
        private _index = _ctrl getVariable ["BRF_row", -1];
        private _row = (uiNamespace getVariable ["BRF_edenPlanRows", []]) param [_index, []];
        if (_row isEqualTo []) exitWith {};
        _row set [3, !(_row select 3)];
        diag_log text format ["[BRF] Eden plan toggle: %1 -> %2", _row select 0, _row select 3];
        _ctrl ctrlSetText (_row call _fnc_rowText);
        _ctrl ctrlSetTextColor (_row call _fnc_rowColor);
    };
    case "save": {
        private _picked = (uiNamespace getVariable ["BRF_edenPlanRows", []]) select {_x select 3};
        diag_log text format ["[BRF] Eden plan save: %1 picked %2", count _picked, _picked apply {_x select 0}];
        if (_picked isEqualTo []) then {""} else {str (_picked apply {[_x select 0, _x select 1]})}
    };
};
