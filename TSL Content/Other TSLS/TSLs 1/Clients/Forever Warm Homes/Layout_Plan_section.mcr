#Version 7
#BeginDescription





















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
String arDir[]={"Horizontal","Vertical"};
PropString strDir(1,arDir,"Direction");


// symbols :  '/'  
//                   'O'   : letter O (not number zero)
//                   '\\'     need to have a double backslash
//                   'X'
//                   ' '      need blank (not empty otherwise TSL doesn't work)



String arHsbId[]={"25","26","18","114","12","130","24","81","82","131","133","79","80","30","87","89","95","99","138","76","74","96","75","73","95","32","139","140"};
char arCross[]={'X','X','X','X','/','/','X','X','X','X','X','/','/','X','X','X','\\','\\','X','X','/','\\','X','/','\\',' ','O','O'};


 if (strDir==arDir[1]) { // vertical
 	String arHsbIdVer[]={"32","4","83","78","12","86","94","71","114","3","5","114","57000","57010","57011","57012","57013","57014","7801","7802"};
	char arCrossVer[]={'X',      'X',  'X',  'X',   '/',     'X',  'X'  ,'X',    ' ',     ' ',  ' ',    ' ',     'X',           ' ',           ' ',      ' ',             ' ',       ' ',           'X',     'X'};
	arHsbId=arHsbIdVer;
	arCross=arCrossVer;
 }


if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(-1); // use color of entity for frame

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();



  Beam arBeam[0]; 
  arBeam  = el.beam();

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bOK = false;
    Beam bm = arBeam[i];


    int iHsbId = arHsbId.find(bm.name("hsbId"));	

	if (iHsbId>-1){

		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    		Point3d ptM = bm.ptCen();
   		Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

		pta.transformBy(csVp);
		ptb.transformBy(csVp);
		PLine L1(pta,ptb);

 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc,ptd);

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}
		PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		dp.draw(bdBeam);

    		char Cross = arCross[iHsbId];
   	
    		if (Cross=='X') {
			dp.draw(L1);
			dp.draw(L2);
    		}	   	

   	
    		if (Cross=='/') {
			dp.draw(L1);
    		}	   	

   	
    		if (Cross=='\\') {
			dp.draw(L2);
    		}	   	


    		if (Cross=='O') {
			Plcir.transformBy(csVp);
			dp.draw(Plcir);
    		}	   	



	}
}













#End
#BeginThumbnail




#End
