// AC Briefing - UI IDs & layout helpers

#define IDD_BRF_VIEWER 88100
#define IDD_BRF_PRESENTER 88200

// 两个界面里的地图控件
#define IDC_BRF_MAP 1000

// ---- 观看端 ----
#define IDC_BRF_V_TITLE 1100
#define IDC_BRF_V_HOST 1101
#define IDC_BRF_V_MODE 1102
#define IDC_BRF_V_HINT 1103
#define IDC_BRF_V_TOP_BAR 1104
#define IDC_BRF_V_BOTTOM_BAR 1105
// 开场动画
#define IDC_BRF_V_INTRO_TOP 1110
#define IDC_BRF_V_INTRO_BOTTOM 1111
#define IDC_BRF_V_INTRO_LINE_A 1112
#define IDC_BRF_V_INTRO_GLOW_A 1113
#define IDC_BRF_V_INTRO_LINE_B 1114
#define IDC_BRF_V_INTRO_GLOW_B 1115
#define IDC_BRF_V_INTRO_MARK 1116
#define IDC_BRF_V_INTRO_TEXT 1117

// ---- 主持端：工具栏按钮，基础 IDC + 工具序号（1-7） ----
#define IDC_BRF_P_TOOL 1200
#define IDC_BRF_P_COLOR 1210
#define IDC_BRF_P_ARROW 1211
#define IDC_BRF_P_UNDO 1212
#define IDC_BRF_P_CLEAR 1213
#define IDC_BRF_P_BGM 1214
#define IDC_BRF_P_SESSION 1215
#define IDC_BRF_P_REBUILD 1216
#define IDC_BRF_P_ACCESS 1217
#define IDC_BRF_P_CLOSE 1218
#define IDC_BRF_P_PLAN 1219
#define IDC_BRF_P_STATUS 1220
#define IDC_BRF_P_MESSAGE 1221
#define IDC_BRF_P_LABEL 1230
#define IDC_BRF_P_LABEL_ICON 1231
// 图标面板（目标点工具时显示在左侧）
#define IDC_BRF_P_ICON_TITLE 1250
#define IDC_BRF_P_ICON_LIST 1251
// 标注权限面板（Zeus 点「权限」时显示在右侧）
#define IDC_BRF_P_ACCESS_TITLE 1270
#define IDC_BRF_P_ACCESS_LIST 1271
// 预案库面板（编排模式时显示在右侧，和权限面板同一个位置）
#define IDC_BRF_P_LIB_TITLE 1280
#define IDC_BRF_P_LIB_LIST 1281
#define IDC_BRF_P_LIB_NAME 1282
#define IDC_BRF_P_LIB_SAVE 1283
#define IDC_BRF_P_LIB_LOAD 1284
#define IDC_BRF_P_LIB_DELETE 1285
// 预案状态条（工具栏下方居中）
#define IDC_BRF_P_PLAN_BANNER 1260
// 主持权被别人占用时的遮罩
#define IDC_BRF_P_LOCK_BG 1240
#define IDC_BRF_P_LOCK_TEXT 1241
#define IDC_BRF_P_TAKEOVER 1242
#define IDC_BRF_P_WATCH 1243

// 顶部工具栏 / 底部状态栏
#define BAR_H (0.042 * safezoneH)
#define BTN_Y (safezoneY + 0.005 * safezoneH)
#define BTN_H (0.032 * safezoneH)
#define BTN_W (0.051 * safezoneW)
#define BTN_X(N) (safezoneX + 0.006 * safezoneW + (N) * 0.0548 * safezoneW)
#define STATUS_Y (safezoneY + safezoneH - BAR_H)

// 右侧面板（权限 / 预案库）
#define PANEL_R_X (safezoneX + safezoneW - 0.226 * safezoneW)
#define PANEL_R_W (0.22 * safezoneW)
#define LIB_LIST_H (0.4 * safezoneH)
#define LIB_ROW_Y(N) (safezoneY + BAR_H + 0.038 * safezoneH + LIB_LIST_H + 0.006 * safezoneH + (N) * 0.038 * safezoneH)

// Eden 场景属性「简报预案」每行一个按钮：基础 IDC + 行号（属性控件组里的 IDC 不能用 100 - 199，见 wiki）
#define IDC_BRF_EDEN_ROW 210

#define TXT_SIZE (0.024 * safezoneH)
#define TXT_SIZE_SMALL (0.021 * safezoneH)
