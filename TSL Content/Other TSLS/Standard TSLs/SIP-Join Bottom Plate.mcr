#Version 8
#BeginDescription
CS-13-09-10-Ver 1.0: TSL to join all bottom plates if more than one exist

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
Unit(1,"mm");

if (_bOnInsert) {
	//Select main SIP panel
	PrEntity ssE("\nSelect Element",Element());

	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) { 
			 Element el = (Element)ents[i];   
			if (el.bIsValid()) { 
			 _Element.append(el);  
			}		
		}
	}

	return;
}

//Check if there are any beams in the element
Element el=_Element[0];
Beam bmAll[]=el.beam();
if(bmAll.length()==0)
{
	eraseInstance();
	return;
}
//Collect all beams which are bottom plates
Beam bmBottomPlate[0];
for(int i=0;i<bmAll.length();i++)
{
	Beam bmCurr=bmAll[i];
	int nType=bmCurr.type();
	if(nType==_kPanelBottomPlate)
	{
		bmBottomPlate.append(bmCurr);
	}

}
if(bmBottomPlate.length()==0)
{
	eraseInstance();
	return;
}
int nSafetyCount=0;

while(nSafetyCount<=100 && bmBottomPlate.length()!=1)
{
	Beam bmPrimary=bmBottomPlate[0];
	Beam bmToJoin=bmBottomPlate[1];
	bmPrimary.dbJoin(bmToJoin);
	bmBottomPlate.removeAt(1);
	nSafetyCount++;
}
if(nSafetyCount==100)
{
	reportNotice("Error in joining bottom plates on panel "+el.number()+" Safety Limit reached");
}


eraseInstance();
return;



#End
#BeginThumbnail



#End
