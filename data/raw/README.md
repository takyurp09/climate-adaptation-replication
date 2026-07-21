# Raw data

Raw replication files are intentionally excluded from version control. Run:

```bash
Rscript R/00_acquire_data.R
```

or set `BURKE_EMERICK_SOURCE` to an existing `replication/` directory. The official package is archived by the AEA at [openICPSR](https://doi.org/10.3886/E114567V1).

The acquisition script attempts the official versioned download, validates the archive against SHA-256 `08db66c5009df7347c5ef225a2d07b79b9e00bc723a90bccb4264d0ff7e7bcff`, extracts it, and checks the required directory contract. If openICPSR presents a browser challenge, download V1 manually to `data/raw/burke_emerick_replication.zip`; checksum validation and extraction remain automatic.
