#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.02.2010  -  version 1.2


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl displays the P-Numbers
/// </summary>

/// <insert>
/// Select an insertion point and a shopdraw view placeholder
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.02" date="17.02.2010"></version>

/// <history>
/// AS - 1.00 - 15.09.2009 	- Pilot version
/// AS - 1.01 - 16.09.2009 	- Pick the current delivery
/// AS - 1.02 - 17.02.2010 	- Add a property for the textheight
/// </history>

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));
PropInt nColor(0, -1, T("|Color|"));

PropDouble dTxtHeight(0, U(10), T("|Text height|"));

String arSAlignment[] = {
	T("|Horizontal|"),
	T("|Vertical|")
};
PropString sAlignment(1, arSAlignment, T("|Alignment|"));
int nAlignment = arSAlignment.find(sAlignment,0);

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	_Pt0 = getPoint(T("|Select a point|"));
	
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}
// get the viewport
Viewport vp = _Viewport[0];
Element el = vp.element();

// element number
String sThisElementNumber = el.number();

// check if viewport has hsbData
if( !el.bIsValid() )
	return;

// find the floorgroup. delivery tsl should be attached to this floorgroup
Group grpEl = el.elementGroup();
Group grpFloor(grpEl.namePart(0)+"\\"+grpEl.namePart(1));

String sScriptName = "LP-Delivery";
Entity arEntTsl[] = grpFloor.collectEntities(FALSE, TslInst(), _kModelSpace);
TslInst tslDelivery;
for( int i=0;i<arEntTsl.length();i++ ){
	TslInst tsl = (TslInst)arEntTsl[i];
	if( tsl.scriptName() == sScriptName ){
		tslDelivery = tsl;
		break;
	}
}
if( !tslDelivery.bIsValid() )
	return;
	

// all deliveries
Map mapAllDeliveries = tslDelivery.map();

String arSDeliveryName[0];
String arSDeliveryDescription[0];
String arSDeliveryDate[0];
String arSDeliveryStatus[0];
Map arMapDelivery[0];
for( int i=0;i<mapAllDeliveries.length();i++ ){
	if( mapAllDeliveries.hasMap(i) && mapAllDeliveries.keyAt(i) == "DELIVERY" ){
		Map mapDelivery = mapAllDeliveries.getMap(i);
		arMapDelivery.append(mapDelivery);
		arSDeliveryName.append(mapDelivery.getString("NAME"));
		arSDeliveryDescription.append(mapDelivery.getString("DESCRIPTION"));
		arSDeliveryDate.append(mapDelivery.getString("DELIVERYDATE"));
		arSDeliveryStatus.append(mapDelivery.getString("DELIVERED"));
	}
}

String sDeliveryName = tslDelivery.propString(T("|Delivery name|"));
int nDeliveryIndex = arSDeliveryName.find(sDeliveryName,0);

// information of this delivery
Map mapDelivery = arMapDelivery[nDeliveryIndex];
Map mapDeliveryGroup = mapDelivery.getMap("DELIVERYGROUP");
int nAmountGroup = mapDeliveryGroup.getInt("AMOUNT");
int nAmountItem = 0;

for( int i=0;i<mapDeliveryGroup.length();i++ ){
	if( mapDeliveryGroup.hasMap(i) && mapDeliveryGroup.keyAt(i) == "DELIVERYITEM" ){
		Map mapDeliveryItem = mapDeliveryGroup.getMap(i);
		String sElementNumber = mapDeliveryItem.getString("NAME");
		if( sElementNumber == sThisElementNumber ){
			nAmountItem = mapDeliveryItem.getInt("AMOUNT");
			break;
		}
	}
}

int nAmount = nAmountGroup * nAmountItem;

Vector3d vxTxt = _XW;
Vector3d vyTxt = _YW;
if( nAlignment == 1 ){
	vxTxt = -_YW;
	vyTxt = _XW;
}

Display dp(nColor);
dp.dimStyle(sDimStyle);
dp.textHeight(dTxtHeight);
dp.draw(nAmount + "X", _Pt0, vxTxt, vyTxt, 1, 0);


#End
#BeginThumbnail


#End
