#include "..\script_component.hpp"
/*
 * 当前玩家能不能打开主持界面：多人游戏里必须是 curator；
 * 单人（包括 Eden 单人预览）不用 Zeus，方便任务作者在预览里编排预案。
 *
 * Return Value:
 * 可以 <BOOL>
 */

hasInterface && {!isMultiplayer || {!isNull getAssignedCuratorLogic player}}
