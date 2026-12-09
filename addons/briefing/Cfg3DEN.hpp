// ---------------------------------------------------------------------------
// Eden：场景属性「简报预案」。任务作者在预览里编排并保存预案，回到 Eden 打开
// 菜单「属性 → 简报预案」勾选要带进任务的，确定后存进 mission.sqm。
// 用场景属性而不是模块：模块是实体，会让任务依赖这个 addon（服务器也得装模组）。
// 尺寸宏的值和 \a3\3DEN\UI\macros.inc 一致（HEMTT 构建时没有 a3 的源文件，不能直接 include）。
// ---------------------------------------------------------------------------
#define EDEN_GRID_H (pixelH * pixelGrid * 0.5)
#define EDEN_SIZE_M 5
#define EDEN_LIST_ROWS 10

class Cfg3DEN {
    class Mission {
        class BRF_Plans {
            displayName = "$STR_BRF_EdenSection";
            class AttributeCategories {
                class BRF_PlansCategory {
                    displayName = "$STR_BRF_EdenCategory";
                    collapsed = 0;
                    class Attributes {
                        class BRF_missionPlans {
                            displayName = "$STR_BRF_EdenAttribute";
                            tooltip = "$STR_BRF_EdenAttributeTooltip";
                            property = "BRF_missionPlans";
                            control = "BRF_PlanPicker";
                            // 运行时由 BRF_fnc_planStore 用 getMissionConfigValue 读；读不到时退回这个公共变量
                            // （多人里 expression 只在服务器上执行，存在任务文件里，服务器不装模组也能执行）
                            expression = "if (!is3DEN && {isNil {getMissionConfigValue 'BRF_missionPlans'}}) then {missionNamespace setVariable ['BRF_missionPlans', _value, true]};";
                            defaultValue = "''";
                        };
                    };
                };
            };
        };
    };

    class Attributes {
        class Default;
        class Title: Default {
            class Controls {
                class Title;
            };
        };
        class BRF_PlanPicker: Title {
            h = QUOTE(EDEN_LIST_ROWS * EDEN_SIZE_M * EDEN_GRID_H);
            attributeLoad = "['load', _this, _value] call BRF_fnc_edenPlans";
            attributeSave = "['save', _this] call BRF_fnc_edenPlans";
            // 每个预案一个按钮，由 BRF_fnc_edenPlans 在 attributeLoad 里用 ctrlCreate 创建（最多 EDEN_LIST_ROWS 个）。
            // 不用列表框：0.5.0 实测在这个窗口里列表框都被建成了静态文本（ctrlType 0），lbAdd 加不进去
            class Controls: Controls {
                class Title: Title {};
            };
        };
    };
};

// 菜单栏「属性」里加一项，打开上面的场景属性窗口
class ctrlMenuStrip;
class Display3DEN {
    class Controls {
        class MenuStrip: ctrlMenuStrip {
            class Items {
                class Attributes {
                    items[] += {"BRF_PlansMenu"};
                };
                class BRF_PlansMenu {
                    text = "$STR_BRF_EdenMenu";
                    action = "edit3DENMissionAttributes 'BRF_Plans';";
                    opensNewWindow = 1;
                };
            };
        };
    };
};
