use 5.030000;
use strict;
use warnings;
use ExtUtils::MakeMaker;

# Same libxml2 as XML::LibXML : ask xml2-config, use the standard location otherwise

chomp (my $inc  = `xml2-config --cflags 2>/dev/null` // '');
chomp (my $libs = `xml2-config --libs 2>/dev/null` // '');

$inc  ||= '-I/usr/include/libxml2';
$libs ||= '-lxml2';

&WriteMakefile
(
  NAME             => 'XML::LibXML::MoreFunctions',
  VERSION_FROM     => 'lib/XML/LibXML/MoreFunctions.pm',
  ABSTRACT_FROM    => 'lib/XML/LibXML/MoreFunctions.pm',
  AUTHOR           => 'Philippe Marguinaud <phi001@>',
  LICENSE          => 'perl_5',
  MIN_PERL_VERSION => '5.030000',
  PREREQ_PM        => { 'XML::LibXML' => 0 },
  TEST_REQUIRES    => { 'Test::More' => 0 },
  LIBS             => [$libs],
  INC              => $inc,
);
