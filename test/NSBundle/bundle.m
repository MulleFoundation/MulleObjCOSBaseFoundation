#import <MulleObjCOSBaseFoundation/MulleObjCOSBaseFoundation.h>


//
// Verifies that NSBundle is built on top of the MulleBundle core and that it
// inherits the string free initializer, path state and loader primitives.
// The concrete dlopen/dlsym behaviour is covered by the MulleBundle tests;
// here we only check the inheritance wiring, which is what the rebase
// changed.
//
int   main( int argc, char *argv[])
{
   NSBundle   *bundle;
   char       *executablePath;

   // NSBundle must be a MulleBundle now
   if( ! [NSBundle instancesRespondToSelector:@selector( pathUTF8String)] ||
       ! [NSBundle instancesRespondToSelector:@selector( executablePathUTF8String)] ||
       ! [NSBundle instancesRespondToSelector:@selector( loadBundle)] ||
       ! [NSBundle instancesRespondToSelector:@selector( lookupSymbolUTF8String:)])
   {
      mulle_printf( "inherits MulleBundle API: FAIL\n");
      return( 1);
   }
   mulle_printf( "inherits MulleBundle API: OK\n");

   // inherited string free main executable lookup
   if( ![NSBundle respondsToSelector:@selector( _mainExecutablePathUTF8String)])
   {
      mulle_printf( "no executable lookup on this platform\n");
      return( 0);
   }

   executablePath = [NSBundle _mainExecutablePathUTF8String];
   if( ! executablePath || ! *executablePath)
   {
      mulle_printf( "executable lookup: FAIL\n");
      return( 1);
   }
   mulle_printf( "executable lookup: OK\n");

   // build a bundle from the executable via the inherited initializer
   bundle = [NSBundle mulleBundleWithPathUTF8String:executablePath];
   if( ! bundle)
   {
      mulle_printf( "initWithPathUTF8String: FAIL\n");
      return( 1);
   }
   free( executablePath);
   mulle_printf( "initWithPathUTF8String: OK\n");

   // the inherited string free path state must reflect the init argument
   if( ! [bundle pathUTF8String] || ! [bundle executablePathUTF8String])
   {
      mulle_printf( "path state: FAIL\n");
      return( 1);
   }
   mulle_printf( "path state: OK\n");

   // a never loaded bundle is not loaded
   if( [bundle isLoaded])
   {
      mulle_printf( "isLoaded (not loaded yet): FAIL\n");
      return( 1);
   }
   mulle_printf( "isLoaded (not loaded yet): OK\n");

   return( 0);
}
