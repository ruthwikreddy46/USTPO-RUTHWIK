using { USTPO_RUTHWIK.db } from '../db/Schema';

service POMangement @(path: 'purchase') {

    entity poHeader as projection on db.POMangement.poHeader;
    entity poItems as projection on db.POMangement.poItems;
    entity goodsReceiptHeader as projection on db.goodsReceipts.goodsReceiptHeader;
    entity grItems as projection on db.goodsReceipts.grItems;
    entity invoiceHeader as projection on db.InvoiceManagement.invoiceHeader;
    entity invoiceItems as projection on db.InvoiceManagement.invoiceItems;
}