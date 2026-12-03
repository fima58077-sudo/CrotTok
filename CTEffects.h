#import <UIKit/UIKit.h>

/// Декоративные эффекты поверх экрана: гирлянда и снег. Все выключены по умолчанию.
/// Слои добавляются только в окно CrotTok, касания они не перехватывают.
@interface CTEffects : NSObject
+ (void)refreshOn:(UIView *)rootView;
@end
