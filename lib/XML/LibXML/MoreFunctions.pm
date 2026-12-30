package XML::LibXML::MoreFunctions;

use 5.030000;
use strict;
use warnings;

use XML::LibXML;

our $VERSION = '0.02';

require XSLoader;
XSLoader::load ('XML::LibXML::MoreFunctions', $VERSION);

1;

__END__

=encoding utf8

=head1 NAME

XML::LibXML::MoreFunctions - More XPath functions for XML::LibXML

=head1 SYNOPSIS

  use XML::LibXML;
  use XML::LibXML::MoreFunctions;

  my $xpc = 'XML::LibXML::XPathContext'->new ();
  $xpc->registerNs (f => 'http://fxtran.net/#syntax');

  &XML::LibXML::MoreFunctions::registerFunctions ($xpc);

  my @stmt = $xpc->findnodes ('.//f:*[ends-with (name (),"-stmt")]', $doc);
  my @expr = $xpc->findnodes ('.//f:named-E[string-join (./f:N/f:n/text ())="PQLCONV"]', $doc);

=head1 DESCRIPTION

libxml2 implements XPath 1.0. This module adds some functions of later versions
of XPath, written in C, to an C<XML::LibXML::XPathContext>.

=head2 registerFunctions ($xpc)

Make the functions below available, without a prefix, in the expressions evaluated
with C<$xpc>. This has to be done for each context. Dies if C<$xpc> is not an
C<XML::LibXML::XPathContext>. Nothing is exported.

=head1 XPATH FUNCTIONS

=head2 ends-with (string, string)

True if the first string ends with the second one. Always true if the second one is empty.

=head2 string-join (node-set, string?)

Concatenate the string values of the nodes, in document order, separated by the second
argument (default is the empty string). All kinds of nodes are accepted: elements, attributes,
text, etc. Nodes whose value is empty count as items, and get a separator.

The first argument has to be a node-set: XPath 1.0 has no sequences of strings.

=head1 SEE ALSO

L<XML::LibXML>, L<XML::LibXML::XPathContext>,
L<https://www.w3.org/TR/xpath-functions/>

=head1 AUTHOR

Philippe Marguinaud, E<lt>phi001@E<gt>

=head1 COPYRIGHT AND LICENSE

Copyright (C) 2021 by Philippe Marguinaud

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself, either Perl version 5.30.0 or,
at your option, any later version of Perl 5 you may have available.

=cut
