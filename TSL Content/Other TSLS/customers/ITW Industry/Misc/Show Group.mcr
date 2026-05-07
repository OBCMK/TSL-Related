#Version 8
#BeginDescription
CKS - 22/05/08 - Designed to show the plot number that the element in the viewport belongs

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
String strDimStyle = "KOS-Walls"; // dimstyle was adjusted for display in paper space, sets textHeight

/////////////////////////

Unit(1,"mm"); // script uses mm

if (_bOnInsert) {
  
   _Pt0 = getPoint("Select location"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
Group grElementGroup;
Element el = vp.element();
grElementGroup=el.elementGroup();
String a="";
String b="";
String c="";
String sCurrInfo = grElementGroup.namePart(1);


Display dp(-1); // use color of entity

dp.dimStyle(strDimStyle); 

// draw the text at insert point
Point3d pT=_Pt0;
dp.draw(sCurrInfo ,pT,_XW,_YW,1,1);















#End
#BeginThumbnail


#End
