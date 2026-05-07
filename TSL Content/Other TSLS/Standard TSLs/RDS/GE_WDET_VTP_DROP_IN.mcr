#Version 8
#BeginDescription
V1.2_RL_Sept 12 2010_Adapted to read map from detials example//VTPBalkCode;V;LapLength;152.4;GapAtEnds;25.4;
V0.1_RL_Sept 10 2010_Used to insert VTP Laps. Works is V 16.1.1 and higher because of the new beam type










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//TSL DESCRIPTION
//This TSL is used in E details or it can be manualy inserted. It will add a plate that connects 2 walls together.
//If used in details do not place limits for the VTPs as this TSL will cut the existing VTP
//Will always stay on the walls

Unit(1,"inch");

//////////////////////////////////////////////////////////////////////////////////////////////////// SET SOME PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={T("Yes"),T("No")};

PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("GENERAL PROPERTIES"));strProp++;
strEmpty0.setReadOnly(true);

//Searches only for this beam code
PropString strBlk(strProp,"A",T("  VTP balk code to search for"));strProp++;
//Can hide plan view when manualy inserted
PropString strTopVisibility(strProp,arYN,T("  Display TSL in plan view"),1);strProp++;
//Group for the VTP
PropString strVTPGroup(strProp,"VTP LAP",T("  Group name for the VTP lap"));strProp++;
//Here you can choose to add this TSL to a group, Left or Right wall
String arAssignment[]={T("Group"),T("Left Wall"),T("Right Wall")};
PropString strAssignment(strProp,arAssignment,T("  Assign new beam to"));strProp++;

PropInt nBmColor(nProp,5,T("  Color of new beam"));nProp++;

PropInt nHsbId(nProp,2000,T("  HsbId for new beam"));nProp++;

PropString strEmpty1(strProp,"- - - - - - - - - - - - - - - -",T("LAP INSERT PROPERTIES"));strProp++;
strEmpty1.setReadOnly(true);

//Lap length per wall
PropDouble dLap(dProp,U(12),T("  Lap length per wall"));dProp++;
//gap at both Ends
PropDouble dCutGap(dProp,U(.125),T("  Gap at ends"));dProp++;
//will increase the lap if remaining plate is smaller than this
PropDouble dExtraLengthAllowed(dProp,U(6),T("  Lap can grow by this much"));dProp++;
dExtraLengthAllowed.setDescription(T("In the event where a small piece of plate is left, this value will allow to remove that small piece and extend the lap to cover that area.\nAn example of this is if you have a near by T connection where it would make sense to extend the lap to the T instead of cutting small pieces of plates"));




if(_bOnInsert){
	showDialogOnce();
	
	String strSelect=T("\nSelect 2 walls");
	PrEntity ssE(strSelect,ElementWall());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
		
		Element elSelected[0];

    		for (int i=0; i<ents.length(); i++) {
			 ElementWall el = (ElementWall)ents[i]; 
			//Here we need to see if the elements are end to end
			 if(el.bIsValid())elSelected.append(el); 
		}
		if(elSelected.length()==2){
			_Element.append(elSelected);
		}
		else{
			reportMessage(T("\nBad selection"));
		}
	}
}
else if(_bOnDbCreated || _bOnElementConstructed){
	if(_Element.length()==1){
		ElementWall el=(ElementWall) _Element[0];
		Point3d ptRefEl=el.ptOrg()-el.dBeamWidth()/2*el.vecZ();
		
		Element arEl[] = el.getConnectedElements();
		
		Element elConnected;
		double dElDist=U(0);
		
		for(int y=0;y<arEl.length();y++){
			ElementWall elConnect=(ElementWall)arEl[y];
			Point3d ptRefElConnect=elConnect.ptOrg()-elConnect.dBeamWidth()/2*elConnect.vecZ();

			if(el.vecX().isParallelTo(elConnect.vecX()) && abs(el.vecZ().dotProduct(ptRefEl-ptRefElConnect))<U(2)){
				LineSeg lnSegConnect(elConnect.ptStartOutline(),elConnect.ptEndOutline());
				Point3d ptForDist=lnSegConnect.closestPointTo(_Pt0);
				double dDistToOrg=Vector3d(_Pt0-ptForDist).length();
				
				if(!elConnected.bIsValid() || dDistToOrg<dElDist){
					elConnected=elConnect;
					dElDist=dDistToOrg;
				}
			}		
		}
		if(elConnected.bIsValid()){
			_Element.append(elConnected);
		}
		else{
			reportMessage(T("\nCould not find a proper VTP Let in candidate for wall ") + el.number());
			eraseInstance();
			return;
		}
	}
	else if(_Element.length()!=2){
		eraseInstance();
		return;
	}
}


if(_bOnElementDeleted)return;

if(_Element.length()!=2){
	eraseInstance();
	return;
}



//Load the properties for the arguments
//VTPBalkCode;V;LapLength;152.4;GapAtEnds;25.4;
if (_Map.hasString("VTPBalkCode"))
{
	strBlk.set( _Map.getString("VTPBalkCode"));
}

String sLapLength;
if (_Map.hasString("LapLength"))
{
	sLapLength= _Map.getString("LapLength");
	double dAux=sLapLength.atof();
	dAux=dAux/25.4;
	dLap.set(dAux);
}

String sCutGap;
if (_Map.hasString("GapAtEnds"))
{
	sCutGap= _Map.getString("GapAtEnds");
	double dAux=sCutGap.atof();
	dAux=dAux/25.4;
	dCutGap.set(dAux);
}



//Analyse the elements
Element arEl[]={_Element[0],_Element[1]};
if(arEl[0].vecX().dotProduct(arEl[0].ptOrg()-arEl[1].ptOrg())>0)arEl.swap(0,1);
	
//this is the index of the smallest wall in width
int nIndexSmaller=arEl[0].dBeamWidth()>arEl[1].dBeamWidth()?1:0;	
	
//Find proper location for _Pt0
Plane pnZCen(arEl[nIndexSmaller].ptOrg()-arEl[nIndexSmaller].vecZ()*arEl[nIndexSmaller].dBeamWidth()/2,arEl[nIndexSmaller].vecZ());
Point3d arPtCollection[0];
arPtCollection.append(arEl[0].plOutlineWall().intersectPoints(pnZCen));
arPtCollection.append(arEl[1].plOutlineWall().intersectPoints(pnZCen));

arPtCollection=Line(arEl[0].ptOrg(),arEl[0].vecX()).orderPoints(arPtCollection);

if(arPtCollection.length()==3){
	_Pt0=arPtCollection[1];
}
else if(arPtCollection.length()==4){
	arPtCollection.removeAt(3);
	arPtCollection.removeAt(0);
	_Pt0.setToAverage(arPtCollection);
}
else{
	reportMessage(T("\nProper points could not be found for a let in VTP between walls ") + arEl[0].number() + T(" and ") + arEl[1].number());
	eraseInstance();
	return;
}
	
	
//add this TSL to the elements
assignToElementGroup(arEl[0]);	
assignToElementGroup(arEl[1]);	
	
	
	
//create a display
Display dp(-1);	
if(strTopVisibility==arYN[1])dp.addHideDirection(_ZW);

	
{
	//make sure only one TSL gets inserted here
	//If a TSL finds one of these. delete. Must look for both Element names because 1 element could have 2 connections
	String arFind[]={arEl[0].number()+"-"+arEl[1].number(),arEl[1].number()+"-"+arEl[0].number()};
	TslInst tslElAll[0];
	tslElAll.append(arEl[0].tslInstAttached());
	tslElAll.append(arEl[1].tslInstAttached());
	for ( int i = 0; i < tslElAll.length(); i++){
		if ( tslElAll[i].scriptName() == scriptName() && tslElAll[i] != _ThisInst)
		{	
			Entity arElEnts[]=tslElAll[i].entity();
			
			String strEl;
			int nElAdded=-1;
			for(int e=0;e<arElEnts.length();e++){
				Element el=(Element)arElEnts[e];
				if(el.bIsValid()){
					strEl+=el.number();
					nElAdded++;
				}
				if(nElAdded==0){
					strEl+="-";
					nElAdded++;
				}
				if(nElAdded==2)break;
			}
			

			if(arFind.find(strEl)>-1){
				eraseInstance();
				return;
			}
		}
	}
}
	
//create a display
{	
	double dZ=U(0);
	Wall w=(Wall)arEl[0];
	if(w.bIsValid())dZ=w.baseHeight();
	
	Point3d ptDp=_Pt0+arEl[0].vecY()*dZ;
	LineSeg ls1(ptDp-U(1.5)*arEl[0].vecZ()-arEl[0].vecX()*dLap ,ptDp+U(1.5)*arEl[0].vecZ()+arEl[0].vecX()*dLap);
	LineSeg ls2(ptDp+U(1.5)*arEl[0].vecZ()-arEl[0].vecX()*dLap ,ptDp-U(1.5)*arEl[0].vecZ()+arEl[0].vecX()*dLap);
	
	dp.draw(ls1);
	dp.draw(ls2);
}
	
	
	
	
	
if(_bOnDbCreated || _bOnInsert || _bOnElementConstructed){	
	
	//Find the plates
	Beam arBm[0];
	{
	
		Body bdFindPlates(_Pt0,_Pt0+arEl[0].vecY()*U(360),U(3));
		
		Beam arBm0[]=arEl[0].vecX().filterBeamsParallel(arEl[0].beam()),arBm1[]=arEl[1].vecX().filterBeamsParallel(arEl[1].beam());
		for(int b=0;b<arBm0.length();b++){
			String strCode=arBm0[b].beamCode().token(0);
			strCode.makeUpper();
			if(strCode==strBlk && arBm0[b].realBody().hasIntersection(bdFindPlates)){
				arBm.append(arBm0[b]);
				break;
			}
		}
		for(int b=0;b<arBm1.length();b++){
			String strCode=arBm1[b].beamCode().token(0);
			strCode.makeUpper();
			if(strCode==strBlk && arBm1[b].realBody().hasIntersection(bdFindPlates)){
				arBm.append(arBm1[b]);
				break;
			}
		}
		
		if(arBm.length()!=2){
			reportMessage(T("\nProper plates could not be found for a let in VTP between walls ") + arEl[0].number() + T(" and ") + arEl[1].number());
			return;
		}
		if(abs(arBm[0].ptCen().Z()-arBm[1].ptCen().Z())>U(0.125)){
			reportMessage(T("\nProper plates could not be found for a let in VTP between walls ") + arEl[0].number() + T(" and ") + arEl[1].number());
			return;
		}
	}//got proper beams
	
	//clear map
	if(_Map.hasEntity("bmLap")){
		Entity ent=_Map.getEntity("bmLap");
		if(ent.bIsValid())ent.dbErase();
		_Map.removeAt("bmLap",0);
	}
	
	
	//Line used latter
	Line lnCenter(arBm[nIndexSmaller].ptCen(),arEl[0].vecX());
	double arDLapSizes[]={arBm[nIndexSmaller].dW(),arBm[nIndexSmaller].dH()};//width, height,length of lap beam. Length appended lower
	
	//create cutting points
	Point3d ptCuts[]={_Pt0-arEl[0].vecX()*(dLap+dCutGap),_Pt0+arEl[0].vecX()*(dLap+dCutGap)};
	Point3d ptPlateEnds[0];
	ptPlateEnds.append(arBm[0].realBody().extremeVertices(arEl[0].vecX()));
	ptPlateEnds.append(arBm[1].realBody().extremeVertices(arEl[0].vecX()));
	
	
	int bDeleteLeft=0,bDeleteRight=0;
	double dLapLeft=dLap,dLapRight=dLap;
	
	double dLookLeft=arEl[0].vecX().dotProduct(ptPlateEnds[0]-ptCuts[0]);
	double dLookRight=-1*arEl[0].vecX().dotProduct(ptPlateEnds[ptPlateEnds.length()-1]-ptCuts[1]);
	//adjust left lap if needed
	if(dLookLeft>U(0)){
		bDeleteLeft=1;
		dLapLeft=dLap-dLookLeft;
	}
	else if(dLookLeft > (-1*dExtraLengthAllowed)){
		bDeleteLeft=1;
		dLapLeft=abs(dLookLeft)+dLap;
	}		
	//adjust right lap if needed
	if(dLookRight>U(0)){
		bDeleteRight=1;
		dLapRight=dLap-dLookRight;
	}
	else if(dLookRight > (-1*dExtraLengthAllowed)){
		bDeleteRight=1;
		dLapRight=abs(dLookRight)+dLap;
	}	
	//Append the last size of the beam (length)
	arDLapSizes.append(dLapLeft+dLapRight);
	
	
	//reset cutting points
	ptCuts[0]=_Pt0-arEl[0].vecX()*(dLapLeft+dCutGap);
	ptCuts[1]=_Pt0+arEl[0].vecX()*(dLapRight+dCutGap);
	
	//Cut or delete Existing plates if needed
	if(bDeleteLeft);//arBm[0].dbErase();
	else{
		Cut ct(ptCuts[0],arEl[0].vecX());
		arBm[0].addToolStatic(ct);
	}
	if(bDeleteRight);//arBm[1].dbErase();
	else{
		Cut ct(ptCuts[1],-arEl[0].vecX());
		arBm[1].addToolStatic(ct);
	}	
	
	//Create ref point for beam and debug display
	Point3d ptRefBm=lnCenter.closestPointTo(_Pt0-arEl[0].vecX()*dLapLeft);
	
	LineSeg lsLapBm1(ptRefBm-U(2)*arEl[0].vecZ(),ptRefBm+U(2)*arEl[0].vecZ()+arEl[0].vecX()*arDLapSizes[2]);
	LineSeg lsLapBm2(ptRefBm+U(2)*arEl[0].vecZ(),ptRefBm-U(2)*arEl[0].vecZ()+arEl[0].vecX()*arDLapSizes[2]);
	
	if(_bOnDebug){
		dp.draw(lsLapBm1);
		dp.draw(lsLapBm2);		
	}
	
	//Create a group for the lap VTP
	Group gr=arEl[0].elementGroup();
	Group grVTP(gr.namePart(0),gr.namePart(1),strVTPGroup);
	if(!grVTP.bExists())grVTP.dbCreate();
	grVTP.setBIsDeliverableContainer(TRUE);
	
	
	//ready to create lap Beam
	Beam bmLap;
	bmLap.dbCreate(ptRefBm,arEl[0].vecX(),arEl[0].vecY(),arEl[0].vecZ(),arDLapSizes[2],arDLapSizes[0],arDLapSizes[1],1,0,0);
	bmLap.setType(_kSFVeryTopDropInPlate);
	bmLap.setColor(nBmColor);
	bmLap.setName(ceil(arDLapSizes[0])+"x"+ceil(arDLapSizes[1]) + " VTP lap");
	bmLap.setHsbId(nHsbId);
	_Map.setEntity("bmLap",bmLap);
	
	//assign to a group
	if(strAssignment==arAssignment[0])grVTP.addEntity(bmLap);
	else if(strAssignment==arAssignment[1])bmLap.assignToElementGroup(arEl[0]);
	else bmLap.assignToElementGroup(arEl[1]);	
}








#End
#BeginThumbnail











#End
