namespace USTPO_RUTHWIK.db;

using {
    managed,
    Currency
} from '@sap/cds/common';

type address {
    street  : String(100);
    city    : String(50);
    state   : String(50);
    country : String(3) default 'IND';
    zipCode : String(10);
}

type poStatus      : String enum {
    Draft;
    Submitted;
    Approved;
    Rejected;
    Closed;
    Cancelled;

}

type materialType  : String enum {
    RawMaterial;
    Service;
    Other;
}

type poItemsStatus : String enum {
    Open;
    PartiallyReceived;
    FullyReceived;
    Cancelled;

}

type grStatus      : String enum {
    Draft;
    Posted;
}

type invoicestatus : String enum {
    Draft;
    Verified;
    Posted;
    Rejected;
    Cancelled
}


context master {
    entity vendor : managed {
        key vendorId            : UUID not null;
            vendorCode          : String(10);
            vendor_FirstName    : String(20) not null;
            vendor_LastName     : String(20) not null;
            vendorName          : String = vendor_FirstName || ' ' || vendor_LastName;
            vendorAddress       : address;
            vendor_GSTNumber    : String(15);
            vendor_contact      : String(10);
            vendor_PaymentTerms : Integer;
            vendor_Email        : String(50) @assert.format: '/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$/.';
            vendor_PhoneNumber  : String     @assert.format: '((\+*)((0[ -]*)*|((91 )*))((\d{12})+|(\d{10})+))|\d{5}([- ]*)\d{6}';
            vendor_Status       : String default 'Active';
            to_invoices         : Composition of many InvoiceManagement.invoiceHeader
                                      on to_invoices.vendor = $self;
            to_poHeader         : Composition of many POMangement.poHeader 
                                      on to_poHeader.vendor = $self;
    }

    entity Material : managed {
        key materialId          : UUID not null;
            materialCode        : String(10);
            materialName        : String(50) not null;
            materialDescription : String(255);
            materialType        : materialType;
            materialPrice       : Decimal(10, 2) not null;
            materialStatus      : String default 'Available';
            percentageGST       : Integer;
            materialUOM         : String(10) not null;
            to_poItems          : Composition of many POMangement.poItems on to_poItems.material = $self;
    }

}

context POMangement {
    entity poHeader : managed {
        key     poId           : UUID not null;
                poNumber       : Integer;
                vendor         : Association to one master.vendor;
                company        : String(30) not null;
                currency       : Currency default 'INR';
                documentDate   : Date;
                deliveryDate   : Date;
                poPaymentTerms : Integer;
        virtual totalPoValue   : Decimal(10, 2); //updated on runtime
                status         : poStatus default 'Draft';
        virtual approvedBy     : String(20);
        virtual approvedAt     : Timestamp;
                remarks        : String(100);
                header_to_poItems     : Composition of many poItems on header_to_poItems.poId = $self; 

    }

    entity poItems {
        key     poItemId         : UUID;
                material         : Association to one master.Material;
                poId             : Association to one poHeader;
                lineItemNo       : Integer;
                description      : String(100);
                quantity         : Integer;
                UOM              : String(10);
                price_PerUnit    : Decimal(10, 2);
                discount         : Integer;
                percentageGST    : Integer;
                lineItemNetValue : Decimal(10, 2);
        virtual receivedQuantity : Integer;
                openQuantity     : Integer;
                poItemsStatus    : poItemsStatus;
                to_goodreceiptItems: Composition of many goodsReceipts.grItems on to_goodreceiptItems.poItemReference= $self;
                to_invoiceItems   : Composition of many InvoiceManagement.invoiceItems on to_invoiceItems.poItemRef = $self;
            
    }

}

context goodsReceipts {
    entity goodsReceiptHeader : managed {
        key grId               : UUID;
            grNumber           : Integer;
            poReference        : Association to one POMangement.poHeader;
            grDate             : Date;
            wareHouse_Location : String(20);
            status             : grStatus;
            to_grItems         : Composition of many grItems on to_grItems.grId = $self;
            
    }

    entity grItems {
        grItemId         : UUID;
        grId             : Association to one goodsReceiptHeader;
        poItemReference  : Association to one POMangement.poItems;
        receivedQuantity : Integer;
        UOM              : String;
        batchNumber      : String;
        remarks          : String(100);
    }
}

context InvoiceManagement {
    entity invoiceHeader : managed {
        key     invoiceId        : UUID;
                //invoiceNumber :Association to one master.vendor;
                vendor           : Association to one master.vendor;
                referencePo      : Association to one POMangement.poHeader;
                referenceGr      : Association to one goodsReceipts.goodsReceiptHeader;
                invoiceDate      : Date;
                postingDate      : Date;
                currency         : Currency;
                totalAmount      : Decimal(10, 2); //without discount and tax
                taxAmount        : Decimal(10, 2);
                finalTotalAmount : Decimal(10, 2);
                status           : invoicestatus;
                verifiedBy       : String(20);
                VerifiedAt       : Timestamp;
                postedBy         : String(20);
                postedAt         : Timestamp;
        virtual rejectedReason   : String(100);
                to_invoiceItems  : Composition of many invoiceItems on to_invoiceItems.invoiceId = $self;

    }

    entity invoiceItems {
        key invoiceItemId : UUID;
            invoiceId     : Association to one invoiceHeader;
            poItemRef     : Association to one POMangement.poItems;
            quantity      : Decimal;
            UoM           : String(10);
            netPrice      : Decimal(10, 2);
            discount      : Decimal(10, 2);
            percentageGST : Decimal(10, 2);
            taxAmount     : Decimal(10, 2);
            totalAmount   : Decimal(10, 2);

    }
}