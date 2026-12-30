#define PERL_NO_GET_CONTEXT
#include "EXTERN.h"
#include "perl.h"
#include "XSUB.h"

#include "ppport.h"


#include <libxml/xmlmemory.h>
#include <libxml/tree.h>
#include <libxml/valid.h>
#include <libxml/xpath.h>
#include <libxml/xpathInternals.h>
#include <libxml/parserInternals.h>
#include <libxml/hash.h>
#include <libxml/xpointer.h>
#include <libxml/debugXML.h>
#include <libxml/xmlerror.h>
#include <libxml/threads.h>
#include <libxml/globals.h>
#include <libxml/pattern.h>


static void
xmlXPathEndsWithFunction (xmlXPathParserContextPtr ctxt, int nargs) 
{
  xmlXPathObjectPtr hay, needle;
  int m, n; 
  int v = 0;

  CHECK_ARITY (2);

  CAST_TO_STRING;
  CHECK_TYPE (XPATH_STRING);
  needle = valuePop (ctxt);

  CAST_TO_STRING;
  hay = valuePop (ctxt);

  if ((hay == NULL) || (hay->type != XPATH_STRING)) 
    {
      xmlXPathFreeObject (hay); 
      xmlXPathFreeObject (needle);
      XP_ERROR (XPATH_INVALID_TYPE);
    }

  m = xmlStrlen (hay->stringval);
  n = xmlStrlen (needle->stringval);

  if (m >= n) 
    if (! xmlStrncmp (hay->stringval + (m - n), needle->stringval, n)) 
      v = 1;

  valuePush (ctxt, xmlXPathNewBoolean (v));

  xmlXPathFreeObject (hay); 
  xmlXPathFreeObject (needle);
}


static void
xmlXPathStringJoinFunction (xmlXPathParserContextPtr ctxt, int nargs) 
{
  xmlXPathObjectPtr nodeset = NULL, separator = NULL;
  xmlBufferPtr buf = NULL;
  xmlChar * res = NULL; 
  int i;

  if ((nargs != 1) && (nargs != 2))
    XP_ERROR (XPATH_INVALID_ARITY);

  CHECK_ARITY (nargs);

  if (nargs == 2)
    {
      CAST_TO_STRING;
      CHECK_TYPE (XPATH_STRING);
      separator = valuePop (ctxt);
    }

  nodeset = valuePop (ctxt);

  if ((nodeset == NULL) ||
      ((nodeset->type != XPATH_NODESET) &&
       (nodeset->type != XPATH_XSLT_TREE)))
    {
      xmlXPathFreeObject (nodeset); 
      xmlXPathFreeObject (separator); 
      XP_ERROR (XPATH_INVALID_TYPE);
    }

  buf = xmlBufferCreate ();

  if (buf == NULL)
    goto memory_error;

  /* Avoid a reallocation for each item */
  xmlBufferSetAllocationScheme (buf, XML_BUFFER_ALLOC_DOUBLEIT);

  if (nodeset->nodesetval != NULL)
    {
      xmlXPathNodeSetSort (nodeset->nodesetval);

      for (i = 0; i < nodeset->nodesetval->nodeNr; i++)
        {
          /* Get the string value whatever the kind of node (attributes and 
             namespaces are not xmlNode structures) */
          xmlChar * str = xmlXPathCastNodeToString (nodeset->nodesetval->nodeTab[i]);
          int err = str == NULL;

          if ((! err) && (i > 0) && (separator != NULL) && (separator->stringval[0] != 0))
            err = xmlBufferCat (buf, separator->stringval) != 0;

          if ((! err) && (str[0] != 0))
            err = xmlBufferCat (buf, str) != 0;

          xmlFree (str);

          if (err)
            goto memory_error;
        }
    }

  if (xmlBufferLength (buf) > 0)
    res = xmlBufferDetach (buf);
  else
    res = xmlStrdup ((const xmlChar *)"");

  if (res == NULL)
    goto memory_error;

  /* The new object owns res */
  valuePush (ctxt, xmlXPathWrapString (res));

  xmlBufferFree (buf);
  xmlXPathFreeObject (nodeset); 
  xmlXPathFreeObject (separator); 

  return;

memory_error:

  if (buf != NULL)
    xmlBufferFree (buf);

  xmlXPathFreeObject (nodeset); 
  xmlXPathFreeObject (separator); 

  XP_ERROR (XPATH_MEMORY_ERROR);
}


MODULE = XML::LibXML::MoreFunctions		PACKAGE = XML::LibXML::MoreFunctions		

PROTOTYPES: DISABLE

void
registerFunctions (sv)
        SV * sv
    PREINIT:
        xmlXPathContextPtr ctxt = NULL;
    CODE:
        if (! (sv_isobject (sv) && sv_derived_from (sv, "XML::LibXML::XPathContext")))
          croak ("registerFunctions: argument is not an XML::LibXML::XPathContext");
        ctxt = INT2PTR (xmlXPathContextPtr, SvIV (SvRV (sv)));
        if (ctxt == NULL) 
          croak ("registerFunctions: missing xpath context");
        xmlXPathRegisterFunc (ctxt, (const xmlChar *)"ends-with", xmlXPathEndsWithFunction);
        xmlXPathRegisterFunc (ctxt, (const xmlChar *)"string-join", xmlXPathStringJoinFunction);
