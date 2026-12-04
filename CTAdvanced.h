#import <UIKit/UIKit.h>

/// Exports/imports only CrotTok preferences. Import accepts JSON with a `settings` dictionary.
void CTExportSettings(UIViewController *host);
void CTImportSettings(UIViewController *host);
