<script setup lang="ts">
import { computed } from 'vue'
import { INVOICES, inr, invoiceName, type Era } from '../lib/eras'

const props = defineProps<{ era: Era; year: number }>()
const rows = computed(() =>
  INVOICES.map((r) => ({ ...r, name: invoiceName(props.era.key, r.id, props.year), money: inr(r.amount) })),
)

// Indicator colours as each era drew them.
const dot = (s: string) => ({ Paid: '#36b37e', Unpaid: '#f5a524', Overdue: '#ff5858', Draft: '#b8c2cc' })[s] ?? '#b8c2cc'
const pill = (s: string) =>
  ({
    Paid: 'background:#e4f5e9;color:#16794c',
    Unpaid: 'background:#fff3e0;color:#9a5b00',
    Overdue: 'background:#fde8e8;color:#c0262d',
    Draft: 'background:#f1f1f1;color:#525252',
  })[s] ?? ''
const v16pill = (s: string) =>
  ({
    Paid: 'background:#e6f7ee;color:#137a4a',
    Unpaid: 'background:#fdf3dc;color:#8a5a00',
    Overdue: 'background:#fde7e7;color:#b42318',
    Draft: 'background:#f3f3f3;color:#525252',
  })[s] ?? ''
</script>

<template>
  <!-- 2011–2012 · WebNotes: glossy header, tabs, Verdana, zebra rows. -->
  <div v-if="era.key === 'webnotes'" class="h-full" style="background:#eef2f6;font-family:Verdana,Geneva,sans-serif;font-size:11px;color:#222">
    <div style="background:linear-gradient(#3f78ad,#1f4c78);color:#fff;padding:7px 10px;display:flex;align-items:center;gap:10px;border-bottom:1px solid #163a5c">
      <b style="font-size:14px;text-shadow:0 1px 0 #0d2a45">ERPNext</b>
      <span style="opacity:.8">Chronos Trading Co.</span>
      <span style="margin-left:auto;opacity:.85">Administrator | <u>Logout</u></span>
    </div>
    <div style="display:flex;gap:2px;padding:6px 8px 0;background:#d9e3ee;border-bottom:1px solid #a9bccf">
      <span v-for="(t, i) in ['Home', 'Accounts', 'Selling', 'Stock', 'Setup']" :key="t"
        :style="i === 1 ? 'background:#eef2f6;border:1px solid #a9bccf;border-bottom-color:#eef2f6;font-weight:bold' : 'background:linear-gradient(#f5f8fb,#cfdbe7);border:1px solid #a9bccf'"
        style="padding:4px 10px;border-radius:4px 4px 0 0;margin-bottom:-1px">{{ t }}</span>
    </div>
    <div style="padding:10px">
      <div style="display:flex;align-items:center;gap:6px;margin-bottom:8px">
        <b style="font-size:13px;color:#1f4c78">Sales Invoice</b>
        <span style="margin-left:auto;padding:3px 9px;border:1px solid #8a8a8a;border-radius:3px;background:linear-gradient(#fff,#dcdcdc)">+ New</span>
        <span style="padding:3px 9px;border:1px solid #8a8a8a;border-radius:3px;background:linear-gradient(#fff,#dcdcdc)">Refresh</span>
      </div>
      <table style="width:100%;border-collapse:collapse;background:#fff;border:1px solid #b9c6d3">
        <tr style="background:linear-gradient(#f4f7fa,#dde5ee)">
          <th style="text-align:left;padding:4px 6px;border-bottom:1px solid #b9c6d3">ID</th>
          <th style="text-align:left;padding:4px 6px;border-bottom:1px solid #b9c6d3">Customer</th>
          <th style="text-align:right;padding:4px 6px;border-bottom:1px solid #b9c6d3">Grand Total</th>
        </tr>
        <tr v-for="(r, i) in rows" :key="r.id" :style="i % 2 ? 'background:#f3f6f9' : ''">
          <td style="padding:4px 6px"><u style="color:#1a5fb4">{{ r.name }}</u></td>
          <td style="padding:4px 6px">{{ r.customer }}</td>
          <td style="padding:4px 6px;text-align:right">{{ r.money }}</td>
        </tr>
      </table>
      <div style="margin-top:6px;color:#666">Showing 5 of 5 · <u style="color:#1a5fb4">More</u></div>
    </div>
  </div>

  <!-- 2013–2015 · Bootstrap: dark navbar, coloured app icons, panels. -->
  <div v-else-if="era.key === 'bootstrap'" class="h-full" style="background:#f5f5f5;font-family:'Helvetica Neue',Helvetica,Arial,sans-serif;font-size:12px;color:#333">
    <div style="background:#222;color:#9d9d9d;padding:9px 12px;display:flex;align-items:center;gap:14px">
      <b style="color:#fff;font-size:14px">ERPNext</b>
      <span>Sales Invoice</span>
      <span style="margin-left:auto;background:#333;border:1px solid #444;border-radius:3px;padding:2px 30px 2px 8px;color:#777">Search…</span>
    </div>
    <div style="display:flex;gap:10px;padding:10px 12px 0">
      <div v-for="a in [['Accounts','#3498db'],['Selling','#1abc9c'],['Stock','#f39c12'],['HR','#9b59b6']]" :key="a[0]" style="text-align:center;width:46px">
        <div :style="`background:${a[1]};border-radius:9px;height:34px;box-shadow:inset 0 -2px 0 rgba(0,0,0,.15)`" />
        <div style="font-size:10px;margin-top:3px;color:#555">{{ a[0] }}</div>
      </div>
    </div>
    <div style="margin:10px 12px;background:#fff;border:1px solid #ddd;border-radius:4px">
      <div style="padding:7px 10px;border-bottom:1px solid #ddd;background:#f5f5f5;display:flex;align-items:center">
        <b>Sales Invoice</b>
        <span style="margin-left:auto;background:#428bca;color:#fff;border-radius:3px;padding:2px 8px;border:1px solid #357ebd">New</span>
      </div>
      <div v-for="r in rows" :key="r.id" style="display:flex;gap:8px;padding:6px 10px;border-bottom:1px solid #eee;align-items:center">
        <span style="color:#428bca;width:86px">{{ r.name }}</span>
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{{ r.customer }}</span>
        <span :style="`background:${dot(r.status)};color:#fff;border-radius:3px;padding:1px 5px;font-size:10px;font-weight:bold`">{{ r.status }}</span>
      </div>
    </div>
  </div>

  <!-- 2016–2018 · the purple desk: flat list, indicator dots, #5e64ff. -->
  <div v-else-if="era.key === 'flatdesk'" class="flex h-full" style="background:#fafbfc;font-family:-apple-system,'Segoe UI',Roboto,sans-serif;font-size:12px;color:#36414c">
    <div style="width:92px;border-right:1px solid #d1d8dd;padding:10px 8px;color:#8d99a6;line-height:2">
      <div style="color:#36414c;font-weight:600">Sales Invoice</div>
      <div>Assigned To</div><div>Created By</div><div>Tags</div>
    </div>
    <div style="flex:1;min-width:0">
      <div style="display:flex;align-items:center;padding:10px 12px;border-bottom:1px solid #d1d8dd;background:#fff">
        <b style="font-size:14px">Sales Invoice</b>
        <span style="margin-left:auto;background:#5e64ff;color:#fff;border-radius:3px;padding:3px 10px">New</span>
      </div>
      <div v-for="r in rows" :key="r.id" style="display:flex;align-items:center;gap:8px;padding:8px 12px;border-bottom:1px solid #ebeff2;background:#fff">
        <span style="width:12px;height:12px;border:1px solid #d1d8dd;border-radius:2px" />
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-weight:500">{{ r.customer }}</span>
        <span style="display:flex;align-items:center;gap:4px;color:#8d99a6;width:64px"><span :style="`width:7px;height:7px;border-radius:50%;background:${dot(r.status)}`" />{{ r.status }}</span>
        <span style="color:#8d99a6;width:74px;text-align:right">{{ r.money }}</span>
      </div>
    </div>
  </div>

  <!-- 2019–2020 · v12: white cards on grey, module cards. -->
  <div v-else-if="era.key === 'cards'" class="h-full" style="background:#f5f7fa;font-family:-apple-system,'Segoe UI',Roboto,sans-serif;font-size:12px;color:#36414c;padding:12px">
    <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-bottom:10px">
      <div v-for="m in [['Accounting','Invoices, payments'],['Selling','Quotations, orders'],['Stock','Items, warehouses']]" :key="m[0]"
        style="background:#fff;border-radius:6px;padding:8px 10px;box-shadow:0 1px 2px rgba(0,0,0,.08)">
        <div style="font-weight:600">{{ m[0] }}</div><div style="color:#8d99a6;font-size:10px">{{ m[1] }}</div>
      </div>
    </div>
    <div style="background:#fff;border-radius:6px;box-shadow:0 1px 2px rgba(0,0,0,.08)">
      <div style="display:flex;padding:8px 12px;border-bottom:1px solid #ebeff2;align-items:center">
        <b style="font-size:13px">Sales Invoice</b>
        <span style="margin-left:auto;background:#5e64ff;color:#fff;border-radius:4px;padding:3px 10px">New</span>
      </div>
      <div v-for="r in rows.slice(0, 4)" :key="r.id" style="display:flex;align-items:center;gap:8px;padding:7px 12px;border-bottom:1px solid #f0f2f5">
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-weight:500">{{ r.customer }}</span>
        <span :style="pill(r.status)" style="border-radius:10px;padding:1px 8px;font-size:10px">{{ r.status }}</span>
        <span style="color:#8d99a6;width:74px;text-align:right">{{ r.money }}</span>
      </div>
    </div>
  </div>

  <!-- 2021–2022 · Workspaces: blue primary, rounded pills, Inter. -->
  <div v-else-if="era.key === 'workspace'" class="flex h-full" style="background:#fff;font-family:Inter,-apple-system,sans-serif;font-size:12px;color:#1f272e">
    <div style="width:96px;background:#f9fafa;border-right:1px solid #e2e6e9;padding:10px 6px;line-height:2.1;color:#505a62">
      <div v-for="(s, i) in ['Home', 'Accounting', 'Selling', 'Stock']" :key="s"
        :style="i === 1 ? 'background:#fff;border-radius:6px;box-shadow:0 1px 2px rgba(0,0,0,.08);color:#1f272e;font-weight:500' : ''" style="padding:0 8px">{{ s }}</div>
    </div>
    <div style="flex:1;min-width:0;padding:10px 12px">
      <div style="display:flex;align-items:center;margin-bottom:8px">
        <b style="font-size:15px">Sales Invoice</b>
        <span style="margin-left:auto;background:#2490ef;color:#fff;border-radius:6px;padding:4px 10px;font-weight:500">+ Add Sales Invoice</span>
      </div>
      <div v-for="r in rows" :key="r.id" style="display:flex;align-items:center;gap:8px;padding:7px 4px;border-bottom:1px solid #f0f2f4">
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-weight:500">{{ r.customer }}</span>
        <span :style="pill(r.status)" style="border-radius:999px;padding:2px 8px;font-size:10px;font-weight:500">{{ r.status }}</span>
        <span style="color:#687178;width:76px;text-align:right">{{ r.money }}</span>
      </div>
    </div>
  </div>

  <!-- 2023–2025 · Espresso: black buttons, quiet greys. -->
  <div v-else-if="era.key === 'espresso'" class="flex h-full" style="background:#fff;font-family:Inter,-apple-system,sans-serif;font-size:12px;color:#171717">
    <div style="width:100px;background:#f8f8f8;border-right:1px solid #ededed;padding:10px 6px;line-height:2.1;color:#525252">
      <div style="display:flex;align-items:center;gap:6px;padding:0 6px;margin-bottom:6px;color:#171717;font-weight:600"><span style="width:14px;height:14px;border-radius:4px;background:#171717" />Chronos</div>
      <div v-for="(s, i) in ['Home', 'Invoices', 'Payments', 'Customers']" :key="s"
        :style="i === 1 ? 'background:#fff;border-radius:6px;box-shadow:0 0 0 1px #ededed;color:#171717' : ''" style="padding:0 8px">{{ s }}</div>
    </div>
    <div style="flex:1;min-width:0;padding:10px 12px">
      <div style="display:flex;align-items:center;margin-bottom:8px">
        <span style="color:#7c7c7c">Accounting /</span><b style="margin-left:4px">Sales Invoice</b>
        <span style="margin-left:auto;background:#171717;color:#fff;border-radius:8px;padding:4px 10px">+ Add</span>
      </div>
      <div v-for="r in rows" :key="r.id" style="display:flex;align-items:center;gap:8px;padding:7px 4px;border-bottom:1px solid #f3f3f3">
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{{ r.customer }}</span>
        <span :style="v16pill(r.status)" style="border-radius:6px;padding:2px 7px;font-size:10px">{{ r.status }}</span>
        <span style="color:#7c7c7c;width:76px;text-align:right;font-variant-numeric:tabular-nums">{{ r.money }}</span>
      </div>
    </div>
  </div>

  <!-- 2026 · today: espresso refined, with the dock. -->
  <div v-else class="relative flex h-full" style="background:#fff;font-family:Inter,-apple-system,sans-serif;font-size:12px;color:#171717">
    <div style="flex:1;min-width:0;padding:12px 14px 52px">
      <div style="display:flex;align-items:center;margin-bottom:10px;gap:6px">
        <b style="font-size:15px">Sales invoices</b>
        <span style="color:#7c7c7c">· 5</span>
        <span style="margin-left:auto;background:#f3f3f3;border-radius:8px;padding:4px 10px;color:#525252">Filter</span>
        <span style="background:#171717;color:#fff;border-radius:8px;padding:4px 10px">New</span>
      </div>
      <div v-for="r in rows" :key="r.id" style="display:flex;align-items:center;gap:10px;padding:8px 6px;border-radius:8px">
        <span style="width:22px;height:22px;border-radius:50%;background:#f3f3f3;display:flex;align-items:center;justify-content:center;font-size:10px;color:#525252">{{ r.customer[0] }}</span>
        <span style="flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{{ r.customer }}</span>
        <span :style="v16pill(r.status)" style="border-radius:6px;padding:2px 7px;font-size:10px">{{ r.status }}</span>
        <span style="color:#7c7c7c;width:76px;text-align:right;font-variant-numeric:tabular-nums">{{ r.money }}</span>
      </div>
    </div>
    <div style="position:absolute;bottom:10px;left:50%;transform:translateX(-50%);display:flex;gap:6px;padding:5px;background:rgba(255,255,255,.85);border:1px solid #ededed;border-radius:14px;box-shadow:0 6px 20px rgba(0,0,0,.08)">
      <span v-for="c in ['#171717', '#7c83ff', '#2490ef', '#36b37e', '#f5a524']" :key="c" :style="`width:24px;height:24px;border-radius:7px;background:${c}`" />
    </div>
  </div>
</template>
