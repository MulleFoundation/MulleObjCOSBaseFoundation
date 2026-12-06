#import <MulleObjCOSBaseFoundation/MulleObjCOSBaseFoundation.h>
#import <MulleObjCBundleFoundation/MulleZipArchive.h>

#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>


static int   check( char *label, int flag)
{
   mulle_printf( "%s: %s\n", label, flag ? "OK" : "FAIL");
   return( flag ? 0 : 1);
}


static void   put_u16( unsigned char *p, unsigned int v)
{
   p[ 0] = (unsigned char) (v & 0xFF);
   p[ 1] = (unsigned char) ((v >> 8) & 0xFF);
}


static void   put_u32( unsigned char *p, unsigned long v)
{
   p[ 0] = (unsigned char) (v & 0xFF);
   p[ 1] = (unsigned char) ((v >> 8) & 0xFF);
   p[ 2] = (unsigned char) ((v >> 16) & 0xFF);
   p[ 3] = (unsigned char) ((v >> 24) & 0xFF);
}


static int   write_stored_zip( char *path, char *name, char *content)
{
   FILE          *fp;
   size_t        nameLen;
   size_t        dataLen;
   unsigned char local[ 30];
   unsigned char central[ 46];
   unsigned char eocd[ 22];
   unsigned long offset;

   nameLen = strlen( name);
   dataLen = strlen( content);

   fp = fopen( path, "wb");
   if( ! fp)
      return( 0);

   memset( local, 0, sizeof( local));
   put_u32( local, 0x04034b50);
   put_u16( local + 4, 20);
   put_u16( local + 8, 0);
   put_u32( local + 18, (unsigned long) dataLen);
   put_u32( local + 22, (unsigned long) dataLen);
   put_u16( local + 26, (unsigned int) nameLen);

   fwrite( local, 1, sizeof( local), fp);
   fwrite( name, 1, nameLen, fp);
   fwrite( content, 1, dataLen, fp);

   offset = 30 + nameLen + dataLen;

   memset( central, 0, sizeof( central));
   put_u32( central, 0x02014b50);
   put_u16( central + 4, 20);
   put_u16( central + 6, 20);
   put_u32( central + 20, (unsigned long) dataLen);
   put_u32( central + 24, (unsigned long) dataLen);
   put_u16( central + 28, (unsigned int) nameLen);
   put_u32( central + 42, 0);

   fwrite( central, 1, sizeof( central), fp);
   fwrite( name, 1, nameLen, fp);

   memset( eocd, 0, sizeof( eocd));
   put_u32( eocd, 0x06054b50);
   put_u16( eocd + 8, 1);
   put_u16( eocd + 10, 1);
   put_u32( eocd + 12, (unsigned long) (sizeof( central) + nameLen));
   put_u32( eocd + 16, offset);

   fwrite( eocd, 1, sizeof( eocd), fp);
   fclose( fp);
   return( 1);
}


int   main( int argc, char *argv[])
{
   MulleBundle   *bundle;
   NSBundle      *nsbundle;
   NSData        *data;
   int           errors;
   char          zipPath[ 64] = "/tmp/mullebundledataXXXXXX";
   int           fd;

   errors = 0;

   // a zip backed MulleBundle
   fd = mkstemp( zipPath);
   if( fd < 0)
   {
      mulle_printf( "mkstemp failed\n");
      return( 1);
   }
   close( fd);
   write_stored_zip( zipPath, "levels/one.txt", "LEVEL");

   bundle = [MulleBundle mulleBundleWithZipPathUTF8String:zipPath];
   if( ! bundle)
   {
      mulle_printf( "zip bundle init: FAIL\n");
      unlink( zipPath);
      return( 1);
   }
   errors += check( "zip bundle init", 1);

   // char * API, NSData result
   data = [bundle dataForResourceUTF8String:"one" ofType:"txt" inDirectory:"levels"];
   errors += check( "data char* found", data != nil);
   errors += check( "data char* length", [data length] == 5);
   errors += check( "data char* content",
                    data && memcmp([data bytes], "LEVEL", 5) == 0);

   // NSString API
   data = [bundle dataForResource:@"one" ofType:@"txt" inDirectory:@"levels"];
   errors += check( "data string found", data != nil);
   errors += check( "data string content",
                    data && memcmp([data bytes], "LEVEL", 5) == 0);

   // missing resource
   data = [bundle dataForResource:@"nope" ofType:@"txt" inDirectory:@"levels"];
   errors += check( "data missing nil", data == nil);

   unlink( zipPath);

   // NSBundle inherits the category, so the selectors must exist there too
   errors += check( "NSBundle responds dataForResource",
                    [NSBundle instancesRespondToSelector:
                       @selector( dataForResource:ofType:inDirectory:)]);

   return( errors ? 1 : 0);
}
