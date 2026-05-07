#Version 8
#BeginDescription
Veriosn 1.2 Reversed
Version 1.1 Revised to allows T connections






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"mm");

Display dp(7);
if (_bOnInsert) {
	 _Element.append(getElement());
	return;
}



if(_Element.length() == 0){eraseInstance(); return;}
Element el  = _Element[0];
Wall w=(Wall)el;
if(!w.bIsValid())return;

Beam arBm[]=el.beam();
if(arBm.length()==0)return;
Beam arVTP[0];

for (int i=0;i<arBm.length();i++){
	String strC=arBm[i].beamCode().token(0);strC.makeUpper();
	if(arBm[i].type()==_kSFTopPlate && strC=="A")arVTP.append(arBm[i]);
}

if(arVTP.length()==0)eraseInstance();

Point3d arPt[]=el.plOutlineWall().vertexPoints(FALSE);
Point3d ptM; ptM.setToAverage(arPt);

for (int i=0;i<arPt.length()-1;i++){
	Point3d pt1=arPt[i],pt2=arPt[i+1];

	Vector3d vSeg;
	if(abs(el.vecZ().dotProduct(pt1-el.ptOrg()))<abs(el.vecZ().dotProduct(pt2-el.ptOrg()))) vSeg=Vector3d(arPt[i+1]-arPt[i]);
	else vSeg=Vector3d(arPt[i]-arPt[i+1]);
	
	
	//(arPt[i]-arPt[i+1]);
	vSeg.normalize();
	
	if(!vSeg.isParallelTo(el.vecX()) && !vSeg.isParallelTo(el.vecY())){
		Point3d ptFare;
		if(el.vecX().dotProduct(arPt[i]-ptM)<0){ 
			if(abs(el.vecX().dotProduct(arPt[i]-ptM)) > abs(el.vecX().dotProduct(arPt[i+1]-ptM))) ptFare=arPt[i];
			else ptFare=arPt[i+1];
			vSeg.vis(ptFare,1);
		
			double dAngle=vSeg.angleTo(el.vecX());
		
			Vector3d vN(ptFare-(ptFare-1*el.vecY()));
			vSeg=vSeg.rotateBy(90+dAngle,vN);
			if(vSeg.dotProduct(ptM-ptFare)>0)vSeg=-vSeg;
			Beam bmVTP;
			double vVTP=0;
			if(arVTP.length()>1){
				for (int r=0;r<arVTP.length();r++){
					Vector3d v(arVTP[r].ptCen()-ptFare);
					if(v.length()>vVTP)bmVTP=arVTP[r];
				}
			}
			else bmVTP=arVTP[0];
			vSeg.vis(ptFare,2);
			Cut ct(ptFare,vSeg);
			bmVTP.addToolStatic(ct,TRUE);
		}
		else{
			if(abs(el.vecX().dotProduct(arPt[i]-ptM)) < abs(el.vecX().dotProduct(arPt[i+1]-ptM))) ptFare=arPt[i];
			else ptFare=arPt[i+1];
			vSeg.vis(ptFare,1);
			//arPt[i].vis(4);
		
			double dAngle=vSeg.angleTo(el.vecX());
		
			Vector3d vN(ptFare-(ptFare-1*el.vecY()));
			vSeg=vSeg.rotateBy(90+dAngle,vN);
			if(vSeg.dotProduct(ptM-ptFare)>0)vSeg=-vSeg;
			Beam bmVTP;
			double vVTP=0;
			if(arVTP.length()>1){
				for (int r=0;r<arVTP.length();r++){
					Vector3d v(arVTP[r].ptCen()-ptFare);
					if(v.length()>vVTP)bmVTP=arVTP[r];
				}
			}
			else bmVTP=arVTP[0];
			vSeg.vis(ptFare,2);
			Cut ct(ptFare,vSeg);
			bmVTP.addToolStatic(ct,TRUE);
		}
	}
}	
	

_Pt0=el.ptOrg();
 

PLine plC;plC.createCircle(_Pt0,el.vecY(),2);	
dp.draw(plC);


eraseInstance();






#End
#BeginThumbnail







#End
