const SHEET_ORDERS = 'Orders_Followup';
const SHEET_LOGS = 'Action_Logs';

function doGet(e) {
  try {
    const params = (e && e.parameter) ? e.parameter : {};
    const search = (params.search || '').toString().trim().toLowerCase();
    const stateFilter = (params.state || 'ALL').toString().trim();
    const page = Math.max(1, parseInt(params.page || '1', 10));
    const pageSize = Math.min(100, Math.max(10, parseInt(params.pageSize || '30', 10)));

    const ss = SpreadsheetApp.getActiveSpreadsheet();
    const sheet = ss.getSheetByName(SHEET_ORDERS);
    if (!sheet) {
      return jsonResponse({ ok: false, error: 'Sheet Orders_Followup not found' });
    }

    const values = sheet.getDataRange().getValues();
    if (values.length < 2) {
      return jsonResponse({ ok: true, kpis: {}, items: [], totalFiltered: 0, page, pageSize });
    }

    const headers = values[0].map(h => h.toString().trim());
    const idx = {};
    headers.forEach((h, i) => { idx[h] = i; });

    // حساب ملخص الحالات على كامل الداتا
    const kpis = {
      totalOrders: values.length - 1,
      delayedAction: 0,
      inProgress: 0,
      delivered: 0,
      canceled: 0,
      totalSales: 0
    };

    const filtered = [];

    for (let r = 1; r < values.length; r++) {
      const row = values[r];
      const fState = (row[idx['followup_state']] || '').toString().trim();
      const salesVal = parseFloat(row[idx['total_sales']] || 0) || 0;
      kpis.totalSales += salesVal;

      if (fState.includes('متأخر')) kpis.delayedAction++;
      else if (fState.includes('تم التسليم')) kpis.delivered++;
      else if (fState.includes('ملغي')) kpis.canceled++;
      else kpis.inProgress++;

      // الفلترة حسب الحالة
      if (stateFilter !== 'ALL' && fState !== stateFilter) {
        continue;
      }

      // البحث برقم الطلب، اسم العميل، الدولة، المدينة، المنتج، أو حالة التوصيل
      if (search) {
        const orderId = (row[idx['order_id']] || '').toString().toLowerCase();
        const custName = (row[idx['customer_name']] || '').toString().toLowerCase();
        const country = (row[idx['order_country']] || '').toString().toLowerCase();
        const city = (row[idx['order_city']] || '').toString().toLowerCase();
        const product = (row[idx['product_name']] || '').toString().toLowerCase();
        const deliv = (row[idx['delivery_status']] || '').toString().toLowerCase();

        const match =
          orderId.includes(search) ||
          custName.includes(search) ||
          country.includes(search) ||
          city.includes(search) ||
          product.includes(search) ||
          deliv.includes(search);

        if (!match) continue;
      }

      filtered.push({
        order_id: row[idx['order_id']],
        order_date: formatDateVal(row[idx['order_date']]),
        shipping_date: formatDateVal(row[idx['shipping_date']]),
        shipping_mode: row[idx['shipping_mode']] || '',
        delivery_status: row[idx['delivery_status']] || '',
        order_status: row[idx['order_status']] || '',
        late_delivery_risk: row[idx['late_delivery_risk']],
        shipping_delay_days: row[idx['shipping_delay_days']],
        market: row[idx['market']] || '',
        order_region: row[idx['order_region']] || '',
        order_country: row[idx['order_country']] || '',
        order_city: row[idx['order_city']] || '',
        customer_name: row[idx['customer_name']] || '',
        customer_segment: row[idx['customer_segment']] || '',
        product_name: row[idx['product_name']] || '',
        category_name: row[idx['category_name']] || '',
        department_name: row[idx['department_name']] || '',
        items_count: row[idx['items_count']] || 0,
        total_quantity: row[idx['total_quantity']] || 0,
        total_sales: salesVal,
        total_amount: parseFloat(row[idx['total_amount']] || 0) || 0,
        total_profit: parseFloat(row[idx['total_profit']] || 0) || 0,
        followup_state: fState,
        action_taken: row[idx['action_taken']] || '',
        action_notes: row[idx['action_notes']] || '',
        assigned_to: row[idx['assigned_to']] || '',
        last_action_date: formatDateVal(row[idx['last_action_date']])
      });
    }

    kpis.totalSales = Math.round(kpis.totalSales * 100) / 100;

    const totalFiltered = filtered.length;
    const totalPages = Math.max(1, Math.ceil(totalFiltered / pageSize));
    const safePage = Math.min(page, totalPages);
    const start = (safePage - 1) * pageSize;
    const pageItems = filtered.slice(start, start + pageSize);

    return jsonResponse({
      ok: true,
      kpis,
      items: pageItems,
      totalFiltered,
      page: safePage,
      totalPages,
      pageSize
    });
  } catch (err) {
    return jsonResponse({ ok: false, error: err.message });
  }
}

function doPost(e) {
  try {
    const body = JSON.parse(e.postData.contents || '{}');
    const orderId = (body.order_id || '').toString().trim();
    if (!orderId) {
      return jsonResponse({ ok: false, error: 'order_id is required' });
    }

    const ss = SpreadsheetApp.getActiveSpreadsheet();
    const sheet = ss.getSheetByName(SHEET_ORDERS);
    if (!sheet) {
      return jsonResponse({ ok: false, error: 'Sheet Orders_Followup not found' });
    }

    const values = sheet.getDataRange().getValues();
    const headers = values[0].map(h => h.toString().trim());
    const idx = {};
    headers.forEach((h, i) => { idx[h] = i; });

    const orderCol = idx['order_id'];
    let targetRow = -1;

    for (let r = 1; r < values.length; r++) {
      if ((values[r][orderCol] || '').toString().trim() === orderId) {
        targetRow = r + 1; // 1-based row index in sheet
        break;
      }
    }

    if (targetRow === -1) {
      return jsonResponse({ ok: false, error: 'Order not found: ' + orderId });
    }

    const nowStr = Utilities.formatDate(new Date(), Session.getScriptTimeZone(), 'yyyy-MM-dd HH:mm:ss');
    const newState = (body.followup_state ?? values[targetRow - 1][idx['followup_state']]).toString();
    const actionTaken = (body.action_taken ?? values[targetRow - 1][idx['action_taken']]).toString();
    const actionNotes = (body.action_notes ?? values[targetRow - 1][idx['action_notes']]).toString();
    const assignedTo = (body.assigned_to ?? values[targetRow - 1][idx['assigned_to']]).toString();

    if (idx['followup_state'] !== undefined) sheet.getRange(targetRow, idx['followup_state'] + 1).setValue(newState);
    if (idx['action_taken'] !== undefined) sheet.getRange(targetRow, idx['action_taken'] + 1).setValue(actionTaken);
    if (idx['action_notes'] !== undefined) sheet.getRange(targetRow, idx['action_notes'] + 1).setValue(actionNotes);
    if (idx['assigned_to'] !== undefined) sheet.getRange(targetRow, idx['assigned_to'] + 1).setValue(assignedTo);
    if (idx['last_action_date'] !== undefined) sheet.getRange(targetRow, idx['last_action_date'] + 1).setValue(nowStr);

    // تسجيل الحركة في Action_Logs إن وُجد التبويب
    const logSheet = ss.getSheetByName(SHEET_LOGS);
    if (logSheet) {
      const logId = 'LOG-' + new Date().getTime();
      logSheet.appendRow([logId, orderId, newState, actionTaken, actionNotes, assignedTo, nowStr]);
    }

    return jsonResponse({
      ok: true,
      message: 'Updated successfully',
      order_id: orderId,
      last_action_date: nowStr
    });
  } catch (err) {
    return jsonResponse({ ok: false, error: err.message });
  }
}

function formatDateVal(val) {
  if (!val) return '';
  if (Object.prototype.toString.call(val) === '[object Date]' && !isNaN(val)) {
    return Utilities.formatDate(val, Session.getScriptTimeZone(), 'yyyy-MM-dd HH:mm');
  }
  return val.toString();
}

function jsonResponse(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}
