## 0.30.0









feature: rebase NSBundle on MulleBundle and add bundle data access

* NSBundle is now a `MulleBundle` subclass: it inherits the string-free resource/locator and loader core `(`_path`,` ``_handle`,` ``_startAddress`,` ``_endAddress`,` `-isLoaded`, `...UTF8String` methods) while keeping the NSString/NSArray/NSDictionary conveniences on top
* new `MulleBundle(Data)` category returns resource contents as `NSData`, served zero-copy from the mapped zip/embedded archive when the bundle is zip-backed and otherwise read from the filesystem, returning `nil` when not found
* `NSTask` gains `-isNewSession` / `-setNewSession:`: when set before `-launch` on POSIX the child leads a new session and, if its standard input is a terminal, takes that terminal as its controlling terminal (needed for a shell on a pty slave to have job control); accepted and ignored on Windows so setting code stays portable


feature: add NSData resource accessors to MulleBundle

* new -dataForResource:ofType:inDirectory: and -dataForResource:ofType: methods that load a bundle resource directly as an NSData
* matching string free -dataForResourceUTF8String:ofType:[inDirectory:] variants for UTF-8 callers
* zip and embedded bundles serve the bytes zero copy out of the mapped archive, filesystem bundles read the resolved file
* unavailable resources return nil instead of raising
* NSBundle inherits the category, so the same accessors work on bundles


feature: rebuild NSBundle on MulleBundle and add NSTask session control

* NSBundle now subclasses MulleBundle (from the new MulleObjCBundleFoundation dependency), inheriting its string free resource locator and loader core; **BREAKING** if you relied on NSBundle deriving directly from NSObject
* NSBundle -bundlePath and -executablePath now derive from the inherited UTF8String state instead of private NSString ivars; -isLoaded is inherited from MulleBundle
* new MulleBundle(Data) category exposes -dataForResource:ofType: and UTF8String variants returning NSData, served zero copy from zip/embedded archives and read from disk otherwise
* NSTask gains -isNewSession / -setNewSession: so a child leads a new POSIX session and takes its stdin tty as controlling terminal, for pty based terminal emulators with job control (accepted but ignored on Windows)


## 0.29.0

Various small improvements
