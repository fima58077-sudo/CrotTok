
#import <UIKit/UIKit.h>

/// Верхний контроллер приложения TikTok
UIViewController *CTTopVC(void);

/// Проверка, принадлежит ли элемент CrotTok
BOOL CTOwnedByCT(UIView *v);

/// Исключить элемент из оформления
void CTMarkSkip(UIView *v);

/// Material You
void CTThemeApplyWindow(UIWindow *w);
void CTThemeApplyControl(UIView *v);
void CTThemeScanView(UIView *root);
void CTThemeRefreshAll(void);

/// Аватарки
void CTAvatarCheck(UIView *v);
void CTAvatarRefreshAll(void);

/// Настройки TikTok и диагностика
void CTInjectCheck(UIViewController *vc);
NSString *CTHierarchyDump(void);
